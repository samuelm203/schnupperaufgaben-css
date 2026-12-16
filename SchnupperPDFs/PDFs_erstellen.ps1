<#
    PDFs_erstellen.ps1

    Füllt eine Word-Vorlage für jede Person aus einer Excel-Liste aus und
    speichert sie als PDF. Zusätzlich entsteht ein Sammel-PDF mit allen Personen.

    ANLEITUNG
    1. In der Word-Vorlage diese Platzhalter eintragen (dürfen mehrfach vorkommen,
       auch in Kopf-/Fusszeile und in Textfeldern):
           {{VORNAME}}      {{NACHNAME}}
           {{BERUF_KURZ}}   z.B. Informatiker Applikationsentwicklung EFZ
           {{BERUF_LANG}}   z.B. Informatiker/in Fachrichtung Applikationsentwicklung EFZ
       Genau so schreiben: Grossbuchstaben, keine Leerzeichen in den Klammern.
    2. Die Excel-Liste (erstes Tabellenblatt) braucht in Zeile 1 die Überschriften
       Vorname, Nachname und Interesse. Reihenfolge egal, weitere Spalten werden ignoriert.
    3. In Berufe.csv (gleicher Ordner wie dieses Script) steht pro Interesse die
       Kurz- und die Langform. Neue Berufe dort ergänzen: in Excel öffnen,
       Zeile hinzufügen, wieder als CSV speichern.
    4. PDFs_erstellen.bat doppelklicken und Liste und Vorlage auswählen.

    Die PDFs landen im Ordner "Ausgabe_<Datum>" neben der Excel-Liste.
    Die Vorlage selbst wird nicht verändert.
    Benötigt: Windows mit Microsoft Word und Microsoft Excel.

    Ohne Dialoge starten:
        .\PDFs_erstellen.ps1 -Liste "C:\...\Liste.xlsx" -Vorlage "C:\...\Vorlage.docx"
#>
param(
    [string]$Liste,
    [string]$Vorlage
)

$ErrorActionPreference = 'Stop'

# Konstanten aus Word
$wdExportFormatPDF      = 17
$wdDoNotSaveChanges     = 0
$wdSectionBreakNextPage = 2
$wdCollapseEnd          = 0
$wdFindStop             = 0
$wdAlertsNone           = 0

$Platzhalter = @('{{VORNAME}}', '{{NACHNAME}}', '{{BERUF_KURZ}}', '{{BERUF_LANG}}')

# ---------------------------------------------------------------------------
# Hilfsfunktionen
# ---------------------------------------------------------------------------

function Select-Datei([string]$titel, [string]$filter, [string]$startOrdner) {
    Add-Type -AssemblyName System.Windows.Forms
    $dialog = New-Object System.Windows.Forms.OpenFileDialog
    $dialog.Title = $titel
    $dialog.Filter = $filter
    if ($startOrdner -and (Test-Path -LiteralPath $startOrdner)) { $dialog.InitialDirectory = $startOrdner }
    # Unsichtbares Fenster im Vordergrund, damit der Dialog nicht hinter anderen Fenstern landet
    $besitzer = New-Object System.Windows.Forms.Form -Property @{ TopMost = $true }
    try {
        if ($dialog.ShowDialog($besitzer) -eq [System.Windows.Forms.DialogResult]::OK) { return $dialog.FileName }
        return $null
    } finally {
        $besitzer.Dispose()
    }
}

# Liest eine Textdatei als UTF-8 oder, falls das nicht passt, als Windows-1252
# (so speichert Excel "CSV (Trennzeichen-getrennt)").
function Read-TextDatei([string]$pfad) {
    $bytes = [System.IO.File]::ReadAllBytes($pfad)
    try {
        $text = (New-Object System.Text.UTF8Encoding($false, $true)).GetString($bytes)
    } catch {
        $text = [System.Text.Encoding]::GetEncoding(1252).GetString($bytes)
    }
    return $text.TrimStart([char]0xFEFF)
}

# Berufe.csv -> Hashtable: Interesse -> @{ Kurz; Lang }
function Read-Berufe([string]$pfad) {
    if (-not (Test-Path -LiteralPath $pfad)) {
        throw "Berufe.csv nicht gefunden. Sie muss im gleichen Ordner wie das Script liegen: $pfad"
    }
    $zeilen = @((Read-TextDatei $pfad) -split "`r?`n" | Where-Object { $_.Trim() -ne '' })
    if ($zeilen.Count -eq 0) { throw "Berufe.csv ist leer: $pfad" }

    $trennzeichen = if ($zeilen[0].Contains(';')) { ';' } else { ',' }
    $kopf = @($zeilen[0].Split($trennzeichen) | ForEach-Object { $_.Trim().Trim('"').Trim() })
    $fehlend = @('Interesse', 'Kurzform', 'Langform' | Where-Object { $kopf -notcontains $_ })
    if ($fehlend.Count -gt 0) {
        throw "In Berufe.csv fehlen die Spalten: $($fehlend -join ', '). Erste Zeile muss lauten: Interesse;Kurzform;Langform"
    }

    $tabelle = @{}   # Schlüssel ohne Unterscheidung von Gross-/Kleinschreibung
    foreach ($eintrag in ($zeilen | ConvertFrom-Csv -Delimiter $trennzeichen)) {
        $interesse = "$($eintrag.Interesse)".Trim()
        if ($interesse -eq '') { continue }
        $tabelle[$interesse] = [pscustomobject]@{
            Kurz = "$($eintrag.Kurzform)".Trim()
            Lang = "$($eintrag.Langform)".Trim()
        }
    }
    return $tabelle
}

# Excel-Liste -> Liste von Personen (Zeile, Vorname, Nachname, Interesse)
function Read-Personen($excel, [string]$pfad) {
    $mappe = $excel.Workbooks.Open($pfad, 0, $true)   # ohne Verknüpfungen, schreibgeschützt
    try {
        $bereich = $mappe.Worksheets.Item(1).UsedRange
        $ersteExcelZeile = $bereich.Row
        $werte = $bereich.Value2
    } finally {
        $mappe.Close($false)
        try { [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($mappe) } catch { }
    }

    if ($null -eq $werte -or $werte -isnot [System.Array] -or $werte.Rank -ne 2) {
        throw "Die Excel-Liste enthält keine Daten (erwartet: Überschriften in Zeile 1, darunter die Personen)."
    }

    $z0 = $werte.GetLowerBound(0); $z1 = $werte.GetUpperBound(0)
    $s0 = $werte.GetLowerBound(1); $s1 = $werte.GetUpperBound(1)

    $spalte = @{}
    for ($s = $s0; $s -le $s1; $s++) {
        $ueberschrift = "$($werte.GetValue($z0, $s))".Trim()
        foreach ($name in 'Vorname', 'Nachname', 'Interesse') {
            if ($ueberschrift -eq $name -and -not $spalte.ContainsKey($name)) { $spalte[$name] = $s }
        }
    }
    $fehlend = @('Vorname', 'Nachname', 'Interesse' | Where-Object { -not $spalte.ContainsKey($_) })
    if ($fehlend.Count -gt 0) {
        throw "In der Excel-Liste fehlen die Spalten: $($fehlend -join ', '). Die Überschriften müssen in Zeile 1 stehen."
    }

    $personen = New-Object System.Collections.ArrayList
    for ($z = $z0 + 1; $z -le $z1; $z++) {
        $person = [pscustomobject]@{
            Zeile     = $ersteExcelZeile + ($z - $z0)
            Vorname   = "$($werte.GetValue($z, $spalte['Vorname']))".Trim()
            Nachname  = "$($werte.GetValue($z, $spalte['Nachname']))".Trim()
            Interesse = "$($werte.GetValue($z, $spalte['Interesse']))".Trim()
        }
        if ($person.Vorname -eq '' -and $person.Nachname -eq '' -and $person.Interesse -eq '') { continue }
        [void]$personen.Add($person)
    }
    return ,$personen
}

# Alle Textbereiche eines Dokuments: Haupttext, Kopf-/Fusszeilen, Fussnoten, Textfelder
function Get-Bereiche($dokument) {
    # Bekannte Word-Eigenheit: Kopf-/Fusszeilen erscheinen erst in StoryRanges,
    # nachdem man einmal darauf zugegriffen hat.
    $null = $dokument.Sections.Item(1).Headers.Item(1).Range.StoryType

    $liste = New-Object System.Collections.ArrayList
    foreach ($story in $dokument.StoryRanges) {
        $teil = $story
        while ($null -ne $teil) {
            [void]$liste.Add($teil)
            $teil = $teil.NextStoryRange
        }
    }
    # Textfelder in Kopf-/Fusszeilen (Word liefert hier alle aus dem ganzen Dokument)
    foreach ($form in $dokument.Sections.Item(1).Headers.Item(1).Shapes) {
        try { if ($form.TextFrame.HasText) { [void]$liste.Add($form.TextFrame.TextRange) } } catch { }
    }
    return ,$liste
}

# Textfelder, die in einem Bereich verankert sind
function Get-TextfelderIn($bereich) {
    $liste = New-Object System.Collections.ArrayList
    try {
        foreach ($form in $bereich.ShapeRange) {
            try { if ($form.TextFrame.HasText) { [void]$liste.Add($form.TextFrame.TextRange) } } catch { }
        }
    } catch { }
    return ,$liste
}

# Ersetzt ab Beginn von $bereich bis zum Ende dieses Textteils jedes $suche durch $ersatz.
# Ersetzt über .Text statt über Word-"Ersetzen", damit Sonderzeichen wie ^ und
# lange Texte keine Probleme machen. Die Formatierung des Platzhalters bleibt erhalten.
function Set-Platzhalter($bereich, [string]$suche, [string]$ersatz) {
    $treffer = $bereich.Duplicate
    $suchen = $treffer.Find
    $suchen.ClearFormatting()
    $suchen.Text = $suche
    $suchen.Forward = $true
    $suchen.Wrap = $wdFindStop
    $suchen.Format = $false
    $suchen.MatchCase = $true
    $suchen.MatchWholeWord = $false
    $suchen.MatchWildcards = $false
    $schutz = 0
    while ($suchen.Execute() -and $schutz -lt 10000) {
        $treffer.Text = $ersatz
        $treffer.Collapse($wdCollapseEnd)
        $schutz++
    }
}

function Set-AllePlatzhalter($bereiche, $werte) {
    foreach ($bereich in $bereiche) {
        foreach ($platzhalter in $werte.Keys) {
            Set-Platzhalter $bereich $platzhalter $werte[$platzhalter]
        }
    }
}

function Get-Werte($person, $beruf) {
    return @{
        '{{VORNAME}}'    = $person.Vorname
        '{{NACHNAME}}'   = $person.Nachname
        '{{BERUF_KURZ}}' = $beruf.Kurz
        '{{BERUF_LANG}}' = $beruf.Lang
    }
}

function Get-Dateiname([string]$text) {
    foreach ($zeichen in [System.IO.Path]::GetInvalidFileNameChars()) {
        $text = $text.Replace([string]$zeichen, '-')
    }
    return $text.Trim().TrimEnd('.')
}

# Prüft die Vorlage auf Platzhalter und warnt bei Tippfehlern
function Test-Vorlage($word, [string]$pfad) {
    $probe = $word.Documents.Add($pfad)
    try {
        $bereiche = Get-Bereiche $probe
        $text = ($bereiche | ForEach-Object { $_.Text }) -join "`n"
    } finally {
        $probe.Close($wdDoNotSaveChanges)
    }

    $gefunden = @([regex]::Matches($text, '\{\{[^{}]*\}\}') | ForEach-Object { $_.Value } | Sort-Object -Unique)
    $bekannt  = @($gefunden | Where-Object { $Platzhalter -ccontains $_ })
    $unbekannt = @($gefunden | Where-Object { $Platzhalter -cnotcontains $_ })

    if ($unbekannt.Count -gt 0) {
        Write-Host "Achtung: Diese Platzhalter in der Vorlage kennt das Script nicht und lässt sie stehen:" -ForegroundColor Yellow
        $unbekannt | ForEach-Object { Write-Host "    $_" -ForegroundColor Yellow }
        Write-Host "    Erlaubt sind: $($Platzhalter -join '  ')" -ForegroundColor Yellow
    }
    if ($bekannt.Count -eq 0) {
        Write-Host "Achtung: In der Vorlage wurde kein einziger Platzhalter gefunden." -ForegroundColor Yellow
        $antwort = Read-Host "Trotzdem weitermachen? (j/n)"
        if ($antwort -notmatch '^\s*j') { throw "Abgebrochen. Bitte zuerst die Platzhalter in die Vorlage eintragen." }
    }
}

# Ein PDF für eine Person
function New-EinzelPdf($word, [string]$vorlage, $werte, [string]$pdfPfad) {
    $dokument = $word.Documents.Add($vorlage)
    try {
        Set-AllePlatzhalter (Get-Bereiche $dokument) $werte
        $dokument.ExportAsFixedFormat($pdfPfad, $wdExportFormatPDF)
    } finally {
        $dokument.Close($wdDoNotSaveChanges)
    }
}

# Sammel-PDF: die Vorlage wird pro Person einmal hintereinander eingefügt
# (jede Kopie auf neuer Seite), danach wird jede Kopie mit ihrer Person gefüllt.
function New-SammelPdf($word, [string]$vorlage, $eintraege, [string]$pdfPfad) {
    $sammel = $word.Documents.Add($vorlage)
    try {
        $abschnitteProKopie = $sammel.Sections.Count
        $anzahl = $eintraege.Count

        for ($i = 2; $i -le $anzahl; $i++) {
            $ende = $sammel.Content
            $ende.Collapse($wdCollapseEnd)
            $ende.InsertBreak($wdSectionBreakNextPage)
            $ende = $sammel.Content
            $ende.Collapse($wdCollapseEnd)
            $ende.InsertFile($vorlage)
        }
        if ($sammel.Sections.Count -ne $anzahl * $abschnitteProKopie) {
            throw "Abschnitte stimmen nicht ($($sammel.Sections.Count) statt $($anzahl * $abschnitteProKopie))."
        }

        # Kopf-/Fusszeilen jedes Abschnitts eigenständig machen, damit jede Kopie
        # ihre eigenen Namen bekommen kann. Seitenzahlen pro Person neu bei 1 beginnen.
        for ($a = 2; $a -le $sammel.Sections.Count; $a++) {
            $abschnitt = $sammel.Sections.Item($a)
            foreach ($typ in 1, 2, 3) {
                foreach ($kf in $abschnitt.Headers.Item($typ), $abschnitt.Footers.Item($typ)) {
                    if ($kf.Exists) { $kf.LinkToPrevious = $false }
                }
            }
            if ((($a - 1) % $abschnitteProKopie) -eq 0) {
                $abschnitt.Headers.Item(1).PageNumbers.RestartNumberingAtSection = $true
                $abschnitt.Headers.Item(1).PageNumbers.StartingNumber = 1
            }
        }

        # Von hinten nach vorne füllen: Die Suche läuft jeweils ab Beginn der Kopie
        # bis Dokumentende, dahinter ist schon alles ersetzt.
        for ($i = $anzahl; $i -ge 1; $i--) {
            $werte = $eintraege[$i - 1].Werte
            $ersterAbschnitt = ($i - 1) * $abschnitteProKopie + 1
            $letzterAbschnitt = $i * $abschnitteProKopie

            $start = $sammel.Sections.Item($ersterAbschnitt).Range.Start
            $bereiche = New-Object System.Collections.ArrayList
            [void]$bereiche.Add($sammel.Range($start, $sammel.Content.End))
            for ($a = $ersterAbschnitt; $a -le $letzterAbschnitt; $a++) {
                $abschnitt = $sammel.Sections.Item($a)
                foreach ($textfeld in (Get-TextfelderIn $abschnitt.Range)) { [void]$bereiche.Add($textfeld) }
                foreach ($typ in 1, 2, 3) {
                    foreach ($kf in $abschnitt.Headers.Item($typ), $abschnitt.Footers.Item($typ)) {
                        if (-not $kf.Exists) { continue }
                        [void]$bereiche.Add($kf.Range)
                        foreach ($textfeld in (Get-TextfelderIn $kf.Range)) { [void]$bereiche.Add($textfeld) }
                    }
                }
            }
            Set-AllePlatzhalter $bereiche $werte
        }

        $sammel.ExportAsFixedFormat($pdfPfad, $wdExportFormatPDF)
    } finally {
        $sammel.Close($wdDoNotSaveChanges)
    }
}

function Close-Com($objekt) {
    if ($null -ne $objekt) {
        try { $objekt.Quit() } catch { }
        try { [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($objekt) } catch { }
    }
}

# ---------------------------------------------------------------------------
# Hauptablauf
# ---------------------------------------------------------------------------

$word = $null
$excel = $null

try {
    $scriptOrdner = $PSScriptRoot

    if (-not $Liste) {
        $Liste = Select-Datei 'Excel-Liste mit den Schnupperlernenden auswählen' `
            'Excel-Dateien (*.xlsx;*.xlsm;*.xls)|*.xlsx;*.xlsm;*.xls' $scriptOrdner
        if (-not $Liste) { Write-Host 'Keine Liste ausgewählt. Abbruch.'; return }
    }
    if (-not $Vorlage) {
        $Vorlage = Select-Datei 'Word-Vorlage auswählen' `
            'Word-Dateien (*.docx;*.dotx;*.docm;*.dotm;*.doc;*.dot)|*.docx;*.dotx;*.docm;*.dotm;*.doc;*.dot' `
            (Split-Path -Parent $Liste)
        if (-not $Vorlage) { Write-Host 'Keine Vorlage ausgewählt. Abbruch.'; return }
    }
    $Liste = (Resolve-Path -LiteralPath $Liste).Path
    $Vorlage = (Resolve-Path -LiteralPath $Vorlage).Path

    Write-Host "Liste:   $Liste"
    Write-Host "Vorlage: $Vorlage"
    Write-Host ''

    $berufe = Read-Berufe (Join-Path $scriptOrdner 'Berufe.csv')

    Write-Host 'Lese Excel-Liste ...'
    $excel = New-Object -ComObject Excel.Application
    $excel.Visible = $false
    $excel.DisplayAlerts = $false
    $personen = Read-Personen $excel $Liste
    Close-Com $excel
    $excel = $null

    # Personen prüfen und Beruf zuordnen
    $gueltig = New-Object System.Collections.ArrayList
    $uebersprungen = New-Object System.Collections.ArrayList
    foreach ($person in $personen) {
        $name = "$($person.Vorname) $($person.Nachname)".Trim()
        if ($person.Vorname -eq '' -or $person.Nachname -eq '') {
            [void]$uebersprungen.Add("Zeile $($person.Zeile) ($name): Vorname oder Nachname fehlt")
        } elseif ($person.Interesse -eq '') {
            [void]$uebersprungen.Add("Zeile $($person.Zeile) ($name): kein Interesse eingetragen")
        } elseif (-not $berufe.ContainsKey($person.Interesse)) {
            [void]$uebersprungen.Add("Zeile $($person.Zeile) ($name): Interesse '$($person.Interesse)' steht nicht in Berufe.csv")
        } elseif ($berufe[$person.Interesse].Kurz -eq '' -or $berufe[$person.Interesse].Lang -eq '') {
            [void]$uebersprungen.Add("Zeile $($person.Zeile) ($name): in Berufe.csv fehlt die Kurz- oder Langform für '$($person.Interesse)'")
        } else {
            [void]$gueltig.Add([pscustomobject]@{
                Person = $person
                Beruf  = $berufe[$person.Interesse]
                Werte  = Get-Werte $person $berufe[$person.Interesse]
            })
        }
    }
    Write-Host "$($personen.Count) Personen in der Liste, davon $($gueltig.Count) vollständig."

    $erstellt = New-Object System.Collections.ArrayList
    $ausgabe = $null

    if ($gueltig.Count -gt 0) {
        $ausgabe = Join-Path (Split-Path -Parent $Liste) ("Ausgabe_" + (Get-Date -Format 'yyyy-MM-dd'))
        New-Item -ItemType Directory -Path $ausgabe -Force | Out-Null

        Write-Host 'Starte Word ...'
        $word = New-Object -ComObject Word.Application
        $word.Visible = $false
        $word.DisplayAlerts = $wdAlertsNone

        Test-Vorlage $word $Vorlage
        Write-Host ''

        $vergebeneNamen = @{}
        $nr = 0
        foreach ($eintrag in $gueltig) {
            $nr++
            $p = $eintrag.Person
            $basis = Get-Dateiname "$($p.Nachname)_$($p.Vorname)_$($eintrag.Beruf.Kurz)"
            $dateiname = $basis
            $zaehler = 2
            while ($vergebeneNamen.ContainsKey($dateiname)) { $dateiname = "$($basis)_$zaehler"; $zaehler++ }
            $vergebeneNamen[$dateiname] = $true
            $pdfPfad = Join-Path $ausgabe "$dateiname.pdf"

            Write-Host "[$nr/$($gueltig.Count)] $($p.Vorname) $($p.Nachname) ... " -NoNewline
            try {
                New-EinzelPdf $word $Vorlage $eintrag.Werte $pdfPfad
                [void]$erstellt.Add($eintrag)
                Write-Host 'ok' -ForegroundColor Green
            } catch {
                Write-Host 'Fehler' -ForegroundColor Red
                [void]$uebersprungen.Add("Zeile $($p.Zeile) ($($p.Vorname) $($p.Nachname)): PDF konnte nicht erstellt werden. Ist die Datei noch offen? ($($_.Exception.Message))")
            }
        }

        if ($erstellt.Count -gt 0) {
            Write-Host 'Erstelle Sammel-PDF ... ' -NoNewline
            try {
                New-SammelPdf $word $Vorlage $erstellt (Join-Path $ausgabe 'Alle.pdf')
                Write-Host 'ok' -ForegroundColor Green
            } catch {
                Write-Host 'Fehler' -ForegroundColor Red
                Write-Host "Das Sammel-PDF konnte nicht erstellt werden: $($_.Exception.Message)" -ForegroundColor Red
                Write-Host 'Die einzelnen PDFs sind trotzdem vollständig.' -ForegroundColor Red
            }
        }
    }

    # Zusammenfassung
    Write-Host ''
    Write-Host "Fertig: $($erstellt.Count) PDF(s) erstellt." -ForegroundColor Green
    if ($ausgabe) { Write-Host "Ordner: $ausgabe" }
    if ($uebersprungen.Count -gt 0) {
        Write-Host ''
        Write-Host "Ohne PDF ($($uebersprungen.Count)):" -ForegroundColor Yellow
        $uebersprungen | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
    }
    if ($erstellt.Count -gt 0) { Invoke-Item -LiteralPath $ausgabe }
}
catch {
    Write-Host ''
    Write-Host "FEHLER: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
finally {
    Close-Com $word
    Close-Com $excel
    [System.GC]::Collect()
    [System.GC]::WaitForPendingFinalizers()
}
