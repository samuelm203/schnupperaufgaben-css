package Aufgabe07;

import java.util.Random;
import java.util.Scanner;

public class Aufgabe07 {
    public static void main(String[] args) {
        int maxVersuche = 5;

        Random random = new Random();
        int geheimeZahl = random.nextInt(100) + 1; // nextInt(100) liefert 0-99, mit +1 wird es 1-100

        Scanner scanner = new Scanner(System.in);

        System.out.println("Es wurde eine Zahl zwischen 1 und 100 generiert. Versuche sie zu erraten. Du hast " + maxVersuche + " Versuche.");

        int versuche = 0;
        while (versuche < maxVersuche) {
            System.out.print("Deine Zahl: ");
            // Text statt einer Zahl würde das Programm abstürzen lassen
            if (!scanner.hasNextInt()) {
                System.out.println("Bitte gib eine ganze Zahl ein.");
                scanner.next(); // ungültige Eingabe verwerfen
                continue;
            }
            int eingabe = scanner.nextInt();

            // Ungültige Eingaben zählen nicht als Versuch
            if (eingabe < 1 || eingabe > 100) {
                System.out.println("Bitte wähle eine Zahl zwischen 1 und 100.");
                continue;
            }

            versuche++;

            if (eingabe == geheimeZahl) {
                System.out.println("Gratulation, du hast es geschafft!");
                return;
            } else if (eingabe > geheimeZahl) {
                System.out.println("Zu hoch!");
            } else {
                System.out.println("Zu tief!");
            }

            System.out.println("Anzahl Versuche übrig: " + (maxVersuche - versuche));
        }

        System.out.println("Niederlage! Die gesuchte Zahl war " + geheimeZahl + ".");
    }
}
