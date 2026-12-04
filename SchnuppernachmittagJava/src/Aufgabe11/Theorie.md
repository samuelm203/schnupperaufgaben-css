# Theorie für Aufgabe 11

## Arrays

Ein **Array** speichert mehrere Werte vom gleichen Datentyp unter einem Namen. Stell dir eine Reihe von Schubladen
vor, die von 0 an nummeriert sind.

```
double[] noten = new double[5];
```

`double[]` -> Ein Array, das Kommazahlen (`double`) speichert. Für ganze Zahlen verwendest du `int[]`.  
`new double[5]` -> Erstellt ein Array mit 5 Plätzen (Nummer 0 bis 4).

```
noten[0] = 5.5;
noten[4] = 4.0;
System.out.println(noten[0]);
```

Ergibt: `5.5`

**Achtung:** Der erste Platz hat die Nummer `0`, der letzte die Nummer `länge - 1`. Mit `noten.length` bekommst du
die Länge des Arrays.

### Kommazahlen einlesen

Eine Kommazahl liest du mit `.nextDouble()` ein. Gib sie mit einem Punkt ein, z.B. `4.5`.

**Achtung:** Ob ein Punkt oder ein Komma erwartet wird, hängt von der Spracheinstellung des Computers ab. Auf einem
Schweizer System funktioniert `4.5`, auf einem deutschen oder österreichischen nur `4,5`. Wenn du mit
`new Scanner(System.in).useLocale(java.util.Locale.US)` einen Scanner erstellst, funktioniert der Punkt überall.

```
Scanner scanner = new Scanner(System.in);
double note = scanner.nextDouble();
```

### Durch alle Plätze gehen

Mit einer For-Schlaufe kommst du an jeden Platz im Array. Die Zählvariable ist dabei die Nummer des Platzes.

```
int[] zahlen = {3, 8, 1};

for (int i = 0; i < zahlen.length; i++) {
    System.out.println("Platz " + i + ": " + zahlen[i]);
}
```

Ergibt:  
`Platz 0: 3`  
`Platz 1: 8`  
`Platz 2: 1`

`{3, 8, 1}` -> So kannst du ein Array direkt mit Werten füllen.  
`i < zahlen.length` -> Die Schlaufe läuft genau so oft, wie das Array Plätze hat.

### Zusammenzählen

Damit du alle Werte zusammenzählen kannst, brauchst du eine Variable ausserhalb der Schlaufe. In jedem Durchgang
zählst du den aktuellen Wert dazu.

```
int[] zahlen = {3, 8, 1};
int summe = 0;

for (int i = 0; i < zahlen.length; i++) {
    summe = summe + zahlen[i];
}

System.out.println(summe);
```

Ergibt: `12`

**Tipp für den Durchschnitt:** Teile die Summe durch die Anzahl Werte (`noten.length`).

**Tipp für die beste Note:** Merke dir in einer Variable die bisher beste Note. Starte mit der ersten Note
(`noten[0]`) und vergleiche in der Schlaufe jede Note damit. Ist eine Note besser, merkst du dir stattdessen diese.
