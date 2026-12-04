# Theorie für Aufgabe 6

In Java kann man mithilfe von Random eine zufällige Zahl generieren lassen. Verwende es dazu wie folgt:
```
Random random = new Random();
int randomZahl = random.nextInt();
```

Willst du nur Zahlen in einem bestimmten Bereich, gibst du in der Klammer an, wie viele verschiedene Zahlen es
geben soll. `nextInt(100)` liefert eine Zahl von 0 bis 99 (die 100 selbst ist nicht dabei):
```
int randomZahl = random.nextInt(100);
```
