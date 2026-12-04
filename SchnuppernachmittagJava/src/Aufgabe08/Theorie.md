# Theorie für Aufgabe 8

## Zahlen und Operator einlesen

Die Zahlen liest du wie gewohnt mit `.nextInt()` (ganze Zahlen) oder `.nextDouble()` (Kommazahlen) ein.
Für den Operator verwendest du `.next()`. Damit liest der Scanner das nächste Wort bzw. Zeichen ein.

```
Scanner scanner = new Scanner(System.in);

int zahl1 = scanner.nextInt();
String operator = scanner.next();
int zahl2 = scanner.nextInt();
```

**Achtung:** Verwende hier **nicht** `.nextLine()` für den Operator. Nach `.nextInt()` bleibt der Zeilenumbruch
(Enter) im Scanner liegen und `.nextLine()` liest nur diesen leeren Rest ein. Die Variable `operator` wäre dann
leer (`""`) und kein `case` würde zutreffen.

## String zu Int

Damit du einen String in einen Integer umwandeln kannst, kannst du den Code von unten verwenden.
```
int number = Integer.parseInt("2");
```

## Switch-Case

Ein `switch case` verwendet man, um mehrere Bedingungen nacheinander zu prüfen.  
**Beispiel:**
```
switch (operator) {
    case "+":
        System.out.println("Addition");
        break;
    case "-":
        System.out.println("Subtraktion");
        break;
    case "*":
        System.out.println("Multiplikation");
        break;
    case "/":
        System.out.println("Division");
        break;

    default:
        System.out.println("error");
        break;
}
```
Hier wird der Reihe nach geprüft, ob die Variable "operator" einem der Operatoren `+`, `-`, `*` oder `/` entspricht.  
Sollte kein Fall (`case`) zutreffen tritt der `default` ein.

`break` wird benötigt, damit immer nur eine Bedingung zutreffen kann. 