package Aufgabe09;

import java.util.Scanner;

public class Aufgabe09 {
    public static void main(String[] args) {
        /*
        Kopiere den Taschenrechner hier hinein und versuche ihn so abzuändern, dass er nur noch einen Input braucht.
        Benutze dazu das Internet, falls du bei etwas Hilfe brauchst.
        */

        Scanner scanner = new Scanner(System.in);

        System.out.print("Gib die Rechnung ein (z.B. 2 + 4 oder 2+4): ");
        String eingabe = scanner.nextLine().replace(" ", ""); // Leerzeichen entfernen

        // Position des Operators suchen. Wir starten bei 1, damit ein Minus
        // am Anfang als Vorzeichen zählt (z.B. -3+5).
        int position = -1;
        for (int i = 1; i < eingabe.length(); i++) {
            char zeichen = eingabe.charAt(i);
            if (zeichen == '+' || zeichen == '-' || zeichen == '*' || zeichen == '/') {
                position = i;
                break;
            }
        }

        if (position == -1) {
            System.out.println("Ungültige Eingabe: Kein Operator gefunden.");
            return;
        }

        String operator = eingabe.substring(position, position + 1);
        double zahl1;
        double zahl2;
        try {
            zahl1 = Double.parseDouble(eingabe.substring(0, position));
            zahl2 = Double.parseDouble(eingabe.substring(position + 1));
        } catch (NumberFormatException e) {
            System.out.println("Ungültige Eingabe: Bitte nur Zahlen verwenden.");
            return;
        }

        double ergebnis = berechne(zahl1, operator, zahl2);

        // NaN ("Not a Number") bedeutet: Die Rechnung war nicht möglich
        if (!Double.isNaN(ergebnis)) {
            System.out.println("Ergebnis: " + ergebnis);
        }
    }

    public static double berechne(double zahl1, String operator, double zahl2) {
        switch (operator) {
            case "+":
                return zahl1 + zahl2;
            case "-":
                return zahl1 - zahl2;
            case "*":
                return zahl1 * zahl2;
            case "/":
                if (zahl2 == 0) {
                    System.out.println("Durch 0 kann man nicht teilen.");
                    return Double.NaN;
                }
                return zahl1 / zahl2;
            default:
                System.out.println("Ungültiger Operator.");
                return Double.NaN;
        }
    }
}
