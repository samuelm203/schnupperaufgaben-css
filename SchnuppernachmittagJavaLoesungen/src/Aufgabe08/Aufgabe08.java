package Aufgabe08;

import java.util.Scanner;

public class Aufgabe08 {
    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);

        double zahl1 = leseZahl(scanner, "Erste Zahl: ");

        System.out.print("Operator (+, -, *, /): ");
        String operator = scanner.next();

        double zahl2 = leseZahl(scanner, "Zweite Zahl: ");

        double ergebnis = berechne(zahl1, operator, zahl2);

        // NaN ("Not a Number") bedeutet: Die Rechnung war nicht möglich
        if (!Double.isNaN(ergebnis)) {
            System.out.println("Ergebnis: " + ergebnis);
        }
    }

    public static double leseZahl(Scanner scanner, String frage) {
        while (true) {
            System.out.print(frage);
            // Text statt einer Zahl würde das Programm abstürzen lassen
            if (scanner.hasNextDouble()) {
                return scanner.nextDouble();
            }
            System.out.println("Bitte gib eine Zahl ein.");
            scanner.next(); // ungültige Eingabe verwerfen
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
