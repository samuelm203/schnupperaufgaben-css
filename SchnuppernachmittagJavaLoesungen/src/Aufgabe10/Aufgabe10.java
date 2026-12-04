package Aufgabe10;

import java.util.Scanner;

public class Aufgabe10 {
    public static void main(String[] args) {
           /*
        Schreibe ein Programm, das einen Tannenbaum in die Konsole zeichnet. Der Benutzer soll eingeben können: wie hoch die Krone gezeichnet werden soll, wie breit und wie hoch der Stamm sein soll.
        Das Programm soll ungefähr so aussehen.


                Wie hoch soll die Tannenbaumkrone werden?
                10
                Wie breit soll der Stamm werden?
                10
                Wie hoch soll der Stamm werden?
                7
                         *
                        ***
                       *****
                      *******
                     *********
                    ***********
                   *************
                  ***************
                 *****************
                *******************
                    **********
                    **********
                    **********
                    **********
                    **********
                    **********
                    **********

          Als Zusatz kannst du alles noch mit Methoden lösen.
          Es sollte die Methoden baumStamm, baumKrone und zeile geben (siehe Theorie.md).
        */

        Scanner scanner = new Scanner(System.in);

        int kroneHoehe = leseZahl(scanner, "Wie hoch soll die Tannenbaumkrone werden? ");
        int stammBreite = leseZahl(scanner, "Wie breit soll der Stamm werden? ");
        int stammHoehe = leseZahl(scanner, "Wie hoch soll der Stamm werden? ");

        zeichneTannenbaum(kroneHoehe, stammBreite, stammHoehe);
    }

    public static int leseZahl(Scanner scanner, String frage) {
        while (true) {
            System.out.print(frage);
            // Text statt einer Zahl würde das Programm abstürzen lassen
            if (scanner.hasNextInt()) {
                int zahl = scanner.nextInt();
                if (zahl >= 1) {
                    return zahl;
                }
            } else {
                scanner.next(); // ungültige Eingabe verwerfen
            }
            System.out.println("Bitte gib eine ganze Zahl ab 1 ein.");
        }
    }

    public static void zeichneTannenbaum(int kroneHoehe, int stammBreite, int stammHoehe) {
        // Die Spalte, in der die Spitze der Krone steht. Krone und Stamm werden
        // an dieser Mitte ausgerichtet. Ist der Stamm breiter als die Krone,
        // rückt die Mitte nach rechts.
        int mitte = Math.max(kroneHoehe - 1, stammBreite / 2);
        baumKrone(kroneHoehe, mitte);
        baumStamm(stammBreite, stammHoehe, mitte);
    }

    public static void baumKrone(int hoehe, int mitte) {
        for (int i = 1; i <= hoehe; i++) {
            zeile(mitte - (i - 1), i * 2 - 1);
        }
    }

    public static void baumStamm(int breite, int hoehe, int mitte) {
        int leerzeichen = mitte - breite / 2;
        for (int i = 0; i < hoehe; i++) {
            zeile(leerzeichen, breite);
        }
    }

    public static void zeile(int leerzeichen, int sterne) {
        for (int i = 0; i < leerzeichen; i++) {
            System.out.print(" ");
        }
        for (int i = 0; i < sterne; i++) {
            System.out.print("*");
        }
        System.out.println();
    }
}
