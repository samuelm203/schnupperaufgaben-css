package Aufgabe08;

import java.util.Scanner;

public class Aufgabe08 {
    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);

        System.out.print("Erste Zahl: ");
        double zahl1 = scanner.nextDouble();

        System.out.print("Operator (+, -, *, /): ");
        String operator = scanner.next();

        System.out.print("Zweite Zahl: ");
        double zahl2 = scanner.nextDouble();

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
