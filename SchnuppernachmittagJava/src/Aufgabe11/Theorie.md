# Theorie für Aufgabe 11

## Arrays

Ein **Array** speichert mehrere Werte vom gleichen Datentyp unter einem Namen. Stell dir eine Reihe von Schubladen
vor, die von 0 an nummeriert sind.

```
char[] reihe = new char[5];
```

`char[]` -> Ein Array, das Zeichen (`char`) speichert. Ein `char` ist ein einzelnes Zeichen in einfachen
Hochkommas, z.B. `'B'`.  
`new char[5]` -> Erstellt ein Array mit 5 Plätzen (Nummer 0 bis 4).

```
reihe[0] = 'B';
reihe[4] = 'S';
System.out.println(reihe[0]);
```

Ergibt: `B`

**Achtung:** Der erste Platz hat die Nummer `0`, der letzte die Nummer `länge - 1`. Mit `reihe.length` bekommst du
die Länge des Arrays.

## Zweidimensionale Arrays

Ein **zweidimensionales Array** ist ein Raster aus Zeilen und Spalten, wie ein Schachbrett oder eine Tabelle. Genau
das brauchst du für den Wald.

```
char[][] wald = new char[3][4]; // 3 Zeilen, 4 Spalten
```

Auf ein Feld greifst du mit zwei Nummern zu: zuerst die Zeile, dann die Spalte.
```
wald[0][0] = 'B'; // oben links
wald[2][3] = 'S'; // unten rechts
```

`wald.length` -> Anzahl Zeilen (hier 3)  
`wald[0].length` -> Anzahl Spalten (hier 4)

### Durch alle Felder gehen

Mit zwei verschachtelten Schlaufen kommst du an jedes Feld: die äussere geht durch die Zeilen, die innere durch die
Spalten.

```
for (int zeile = 0; zeile < wald.length; zeile++) {
    for (int spalte = 0; spalte < wald[0].length; spalte++) {
        wald[zeile][spalte] = '-';
        System.out.print(wald[zeile][spalte] + " ");
    }
    System.out.println(); // nach jeder Zeile eine neue Zeile beginnen
}
```

Ergibt:  
`- - - -`  
`- - - -`  
`- - - -`

### Nachbarn finden

Die Nachbarn von einem Feld `[zeile][spalte]` liegen eine Zeile und/oder eine Spalte daneben:

```
[zeile-1][spalte-1]  [zeile-1][spalte]  [zeile-1][spalte+1]
[zeile  ][spalte-1]     DAS FELD        [zeile  ][spalte+1]
[zeile+1][spalte-1]  [zeile+1][spalte]  [zeile+1][spalte+1]
```

**Achtung am Rand:** Ein Feld in der obersten Zeile hat keine Nachbarn darüber. Wenn du trotzdem auf
`wald[-1][spalte]` zugreifst, stürzt dein Programm ab (`ArrayIndexOutOfBoundsException`). Prüfe deshalb immer
zuerst, ob die Nummer gültig ist:

```
if (zeile >= 0 && zeile < wald.length && spalte >= 0 && spalte < wald[0].length) {
    // Feld existiert
}
```

## Zufall

Mit `random.nextDouble()` bekommst du eine Zufallszahl zwischen 0 und 1. Damit kannst du Wahrscheinlichkeiten
umsetzen:

```
Random random = new Random();

if (random.nextDouble() < 0.3) {
    // passiert in etwa 30% der Fälle
}
```
