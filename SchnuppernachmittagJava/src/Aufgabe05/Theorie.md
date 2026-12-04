# Theorie für Aufgabe 5

## Der Modulo-Operator `%`

Der Operator `%` heisst **Modulo**. Er teilt eine Zahl durch eine andere und gibt dir den **Rest** der Division
zurück.

Du kennst das vom schriftlichen Teilen aus der Schule: 17 geteilt durch 5 ist 3, Rest 2.

```
int rest = 17 % 5;
System.out.println(rest);
```

Ergibt: `2`

**Weitere Beispiele:**

| Rechnung | Erklärung       | Ergebnis |
|----------|-----------------|----------|
| `10 % 3` | 10 = 3 · 3 + 1  | `1`      |
| `15 % 3` | 15 = 5 · 3 + 0  | `0`      |
| `5 % 3`  | 5 = 1 · 3 + 2   | `2`      |
| `4 % 5`  | 4 = 0 · 5 + 4   | `4`      |

### Prüfen, ob eine Zahl teilbar ist

Wenn der Rest `0` ist, geht die Division genau auf. Die Zahl ist also **teilbar**.

```
int zahl = 12;

if (zahl % 3 == 0) {
    System.out.println(zahl + " ist durch 3 teilbar");
}
```

Ergibt: `12 ist durch 3 teilbar`

`zahl % 3` -> Rest, wenn man `zahl` durch 3 teilt  
`== 0` -> Prüft, ob dieser Rest 0 ist

### Mehrere Bedingungen mit `&&`

Mit `&&` (und) kannst du zwei Bedingungen verbinden. Der Code wird nur ausgeführt, wenn **beide** zutreffen.

```
int zahl = 30;

if (zahl % 2 == 0 && zahl % 5 == 0) {
    System.out.println(zahl + " ist durch 2 und durch 5 teilbar");
}
```

Ergibt: `30 ist durch 2 und durch 5 teilbar`

**Tipp für FizzBuzz:** Achte auf die Reihenfolge deiner `if`-Abfragen. Prüfe zuerst, ob die Zahl durch 3 **und** 5
teilbar ist. Sonst gibt dein Programm bei 15 nur "Fizz" aus.
