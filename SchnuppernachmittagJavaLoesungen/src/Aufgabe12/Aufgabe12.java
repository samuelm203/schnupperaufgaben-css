package Aufgabe12;

import java.util.Random;
import java.util.Scanner;

public class Aufgabe12 {

    static final char BAUM = 'B';
    static final char STEIN = 'S';
    static final char BODEN = '-';
    static final char FEUER = 'F';
    static final char VERGLUEHT = 'f';

    static final int ANZAHL_SCHRITTE = 100;
    static final int PAUSE_MS = 500;

    static Random random = new Random();

    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);

        double z = leseZahl(scanner, "Wahrscheinlichkeit, dass sich ein Baum entzündet (in %, z.B. 0.1): ", 0) / 100;
        double w = leseZahl(scanner, "Wahrscheinlichkeit, dass ein neuer Baum wächst (in %, z.B. 2): ", 0) / 100;
        int breite = (int) leseZahl(scanner, "Breite des Waldes: ", 1);
        int tiefe = (int) leseZahl(scanner, "Tiefe des Waldes: ", 1);

        char[][] wald = erstelleWald(breite, tiefe);

        for (int schritt = 0; schritt <= ANZAHL_SCHRITTE; schritt++) {
            zeichneWald(wald, schritt);
            wald = naechsterSchritt(wald, z, w);
            warte(PAUSE_MS);
        }
    }

    public static char[][] erstelleWald(int breite, int tiefe) {
        char[][] wald = new char[tiefe][breite];
        for (int zeile = 0; zeile < tiefe; zeile++) {
            for (int spalte = 0; spalte < breite; spalte++) {
                double zufall = random.nextDouble();
                if (zufall < 0.6) {
                    wald[zeile][spalte] = BAUM;
                } else if (zufall < 0.7) {
                    wald[zeile][spalte] = STEIN;
                } else {
                    wald[zeile][spalte] = BODEN;
                }
            }
        }
        return wald;
    }

    public static char[][] naechsterSchritt(char[][] alt, double z, double w) {
        int tiefe = alt.length;
        int breite = alt[0].length;
        char[][] neu = new char[tiefe][breite];

        for (int zeile = 0; zeile < tiefe; zeile++) {
            for (int spalte = 0; spalte < breite; spalte++) {
                char feld = alt[zeile][spalte];

                if (feld == BAUM) {
                    if (hatBrennendenNachbarn(alt, zeile, spalte) || random.nextDouble() < z) {
                        neu[zeile][spalte] = FEUER;
                    } else {
                        neu[zeile][spalte] = BAUM;
                    }
                } else if (feld == FEUER) {
                    neu[zeile][spalte] = VERGLUEHT;
                } else if (feld == VERGLUEHT) {
                    neu[zeile][spalte] = BODEN;
                } else if (feld == BODEN) {
                    if (random.nextDouble() < w) {
                        neu[zeile][spalte] = BAUM;
                    } else {
                        neu[zeile][spalte] = BODEN;
                    }
                } else {
                    // Steine bleiben Steine
                    neu[zeile][spalte] = feld;
                }
            }
        }
        return neu;
    }

    public static boolean hatBrennendenNachbarn(char[][] wald, int zeile, int spalte) {
        for (int dz = -1; dz <= 1; dz++) {
            for (int ds = -1; ds <= 1; ds++) {
                if (dz == 0 && ds == 0) {
                    continue;
                }
                int z = zeile + dz;
                int s = spalte + ds;
                if (z >= 0 && z < wald.length && s >= 0 && s < wald[0].length) {
                    if (wald[z][s] == FEUER) {
                        return true;
                    }
                }
            }
        }
        return false;
    }

    public static void zeichneWald(char[][] wald, int schritt) {
        System.out.println();
        System.out.println("Zeitschritt " + schritt);
        for (char[] zeile : wald) {
            for (char feld : zeile) {
                System.out.print(feld + " ");
            }
            System.out.println();
        }
    }

    public static double leseZahl(Scanner scanner, String frage, int minimum) {
        while (true) {
            System.out.print(frage);
            String eingabe = scanner.nextLine().trim().replace(',', '.');
            try {
                double zahl = Double.parseDouble(eingabe);
                if (zahl >= minimum) {
                    return zahl;
                }
            } catch (NumberFormatException e) {
            }
            System.out.println("Bitte gib eine gültige Zahl ein (" + minimum + " oder grösser).");
        }
    }

    public static void warte(int millisekunden) {
        try {
            Thread.sleep(millisekunden);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}
