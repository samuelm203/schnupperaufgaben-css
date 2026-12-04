# Theorie für Aufgabe 12

Wie Arrays funktionieren, weisst du aus Aufgabe 11. Hier geht es einen Schritt weiter.

## Der Datentyp char

Ein `char` ist ein einzelnes Zeichen in einfachen Hochkommas, z.B. `'B'`. Ein `char[]` ist ein Array aus solchen
Zeichen.

```
char feld = 'B';
```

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

## Warten

Mit `Thread.sleep(500);` wartet dein Programm 500 Millisekunden, also eine halbe Sekunde.

`Thread.sleep` kann theoretisch unterbrochen werden. Java verlangt deshalb, dass du das angibst. Ergänze dazu
`throws InterruptedException` hinter `main(String[] args)`. Sonst lässt sich dein Programm nicht starten.

```
public static void main(String[] args) throws InterruptedException {
    Thread.sleep(500);
}
```

Verwendest du `Thread.sleep` in einer eigenen Methode, braucht auch diese Methode `throws InterruptedException`.
