# Theorie für Aufgabe 4

## Schlaufen

Schlaufen werden dazu verwendet, Abläufe in einem Programm **mehrmals auszuführen**.

### While-Schlaufe

Eine **While-Schlaufe** wiederholt den Code in den geschweiften Klammern, solange die Bedingung zutrifft.

```
int x = 0;
int y = 10;

while (x <= y) {
    System.out.println(x);
    x = x + 1;
}
```

Ergibt: `0` `1` `2` `3` `4` `5` `6` `7` `8` `9` `10`

`while` -> Definiertes Schlüsselwort (wie `if`), kennzeichnet eine While-Schlaufe  
`(x <= y)` -> Der Code wird ausgeführt, solange diese Bedingung zutrifft.

Bei diesem Beispiel werden zwei Variablen erstellt. `x` ist kleiner oder gleich `y`, also wird der Code in der
Schlaufe ausgeführt.  
In der Schlaufe wird `x` um 1 erhöht. Dann wird wieder überprüft, ob `x` kleiner oder gleich `y` ist.  
Das passiert jetzt so lange, bis `x` grösser als `y` ist. Dann geht das Programm nach der Schlaufe weiter.

### For-Schlaufe

Eine For-Schlaufe funktioniert gleich wie die While-Schlaufe, nur dass man die **hochzuzählende Variable** direkt im
**Kopf der Schlaufe** erstellt und hochzählt.

```
for(int x = 0; x <= 10; x++) {
    System.out.println(x);
}
```

Ergibt: `0` `1` `2` `3` `4` `5` `6` `7` `8` `9` `10`

`for` -> Definiertes Schlüsselwort (wie `if`), kennzeichnet eine For-Schlaufe  
`int x = 0;` -> Erstes Segment: Hier wird eine Variable erstellt.  
`x <= 10;` -> Zweites Segment: Die Bedingung. Solange sie erfüllt ist, wird der Code in der Schlaufe ausgeführt.  
`x++` -> Drittes Segment: Nach jedem Durchlauf wird die Variable hochgezählt.

`x++` macht dasselbe wie `x = x + 1`.

**Beispiel:**
```
for(int i = 0; i < 5; i++) {
    if(i % 2 == 0) {
        System.out.println(i + " ist gerade");
    } else {
        System.out.println(i + " ist ungerade");
    }
}
```
Ergibt:  
`0 ist gerade`  
`1 ist ungerade`  
`2 ist gerade`  
`3 ist ungerade`  
`4 ist gerade`

