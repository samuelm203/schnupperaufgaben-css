# Theorie für Aufgabe 10

## Methoden

Eine **Methode** ist ein Stück Code mit einem Namen. Du schreibst den Code einmal und kannst ihn danach so oft
aufrufen, wie du willst. Das macht dein Programm kürzer und übersichtlicher.

Du kennst schon eine Methode: `main`. Dort startet jedes Java-Programm.

**Aufbau einer Methode:**
```
public static void begruesse() {
    System.out.println("Hallo!");
}
```

`public static` -> Muss für den Moment einfach immer davor stehen.  
`void` -> Die Methode gibt nichts zurück, sie führt nur etwas aus.  
`begruesse` -> Der Name der Methode. Du kannst ihn frei wählen.  
`()` -> In die Klammern kommen die Parameter (siehe unten). Hier gibt es keine.

Die Methode wird ausserhalb von `main`, aber innerhalb der Klasse geschrieben:
```
public class Aufgabe10 {

    public static void main(String[] args) {
        begruesse();
        begruesse();
    }

    public static void begruesse() {
        System.out.println("Hallo!");
    }
}
```

Ergibt:  
`Hallo!`  
`Hallo!`

`begruesse();` -> So wird die Methode **aufgerufen**. Der Code darin wird dann ausgeführt.

### Parameter

Mit **Parametern** kannst du der Methode Werte mitgeben. Sie funktionieren wie Variablen, die nur in der Methode
gelten.

```
public static void sterne(int anzahl) {
    for (int i = 0; i < anzahl; i++) {
        System.out.print("*");
    }
    System.out.println();
}
```

Aufruf:
```
sterne(3);
sterne(5);
```

Ergibt:  
`***`  
`*****`

`int anzahl` -> Ein Parameter mit dem Datentyp `int` und dem Namen `anzahl`.  
`sterne(3)` -> Beim Aufruf wird `anzahl` auf `3` gesetzt.

Du kannst auch mehrere Parameter verwenden. Sie werden mit einem Komma getrennt:
```
public static void zeile(int leerzeichen, int sterne) {
    ...
}

zeile(4, 3);
```

### Methoden mit Rückgabewert

Statt `void` kannst du einen Datentyp schreiben. Dann gibt die Methode mit `return` einen Wert zurück.

```
public static int verdoppeln(int zahl) {
    return zahl * 2;
}

int ergebnis = verdoppeln(7);
System.out.println(ergebnis);
```

Ergibt: `14`

**Tipp für den Tannenbaum:** Schreibe zuerst die Methode `zeile(leerzeichen, sterne)`, die eine einzelne Zeile
zeichnet. Die Methoden `baumKrone` und `baumStamm` rufen dann in einer Schlaufe nur noch `zeile` auf.
