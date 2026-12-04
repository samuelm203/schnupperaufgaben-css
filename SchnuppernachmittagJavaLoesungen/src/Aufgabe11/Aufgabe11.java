package Aufgabe11;

import java.util.Scanner;

public class Aufgabe11 {
    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);
        double[] noten = new double[5];

        for (int i = 0; i < noten.length; i++) {
            System.out.print("Note " + (i + 1) + ": ");
            // Text statt einer Zahl würde das Programm abstürzen lassen
            if (!scanner.hasNextDouble()) {
                System.out.println("Bitte gib eine Zahl ein, z.B. 4.5");
                scanner.next(); // ungültige Eingabe verwerfen
                i--; // diesen Platz nochmals abfragen
                continue;
            }
            double note = scanner.nextDouble();

            if (note < 1 || note > 6) {
                System.out.println("Eine Note muss zwischen 1 und 6 liegen.");
                i--;
                continue;
            }

            noten[i] = note;
        }

        double summe = 0;
        double beste = noten[0];
        double schlechteste = noten[0];

        for (int i = 0; i < noten.length; i++) {
            summe = summe + noten[i];

            if (noten[i] > beste) {
                beste = noten[i];
            }
            if (noten[i] < schlechteste) {
                schlechteste = noten[i];
            }
        }

        double durchschnitt = summe / noten.length;
        // Nur für die Anzeige auf zwei Stellen nach dem Komma runden. Für "Bestanden"
        // wird der genaue Wert verwendet, sonst würde z.B. 3.996 zu 4.0 aufgerundet.
        double gerundet = Math.round(durchschnitt * 100) / 100.0;

        System.out.println("Durchschnitt: " + gerundet);
        System.out.println("Beste Note: " + beste);
        System.out.println("Schlechteste Note: " + schlechteste);

        // Zusatz
        if (durchschnitt >= 4) {
            System.out.println("Bestanden");
        } else {
            System.out.println("Nicht bestanden");
        }
    }
}
