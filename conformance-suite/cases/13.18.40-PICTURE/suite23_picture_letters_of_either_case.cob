      *>--- conformance-case
      *> id: suite23_picture_letters_of_either_case
      *> rules: [SR-13.18.40.3-3, 2014-SR-13.18.40.2-3,
      *>    2002-SR-13.16.38.2-3, 2002-GR-13.16.38.4-5,
      *>    2014-GR-13.18.40.4-5, GR-13.18.40.5-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR3: the picture symbols follow §2023:8.1.3,
      *> by which a basic letter outside a literal is "treated in a
      *> case-insensitive manner" (§2023:8.1.3.2 GR3a), and a currency
      *> symbol that is in the COBOL character repertoire does too
      *> (§2023:12.3.7.3 SR20).
      *> Every letter that is a picture symbol is written in lower
      *> case: a, b, cr, db, e, n, p, s, v, x and z. The currency
      *> symbol U is written u and U in one floating string, which has
      *> to be of one symbol (SR28).
      *> Fails if a lower case letter is refused, is taken for another
      *> symbol, or is a currency symbol of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PLOW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 PIC a(3).
       01  X1 PIC x(2)bx(2).
       01  N1 PIC n(3).
       01  Z1 PIC zz9.99.
       01  U1 PIC uuU9.
       01  C1 PIC 99cr.
       01  D1 PIC 99db.
       01  E1 PIC +9.99e+99.
       01  S1 PIC s9(2)v9.
       01  P1 PIC 9pp.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "abcd" TO A1.
           DISPLAY "A  [" A1 "]".
           MOVE "wxyz" TO X1.
           DISPLAY "XB [" X1 "]".
           MOVE N"klmo" TO N1.
           IF N1 = N"klm"
               DISPLAY "N  THREE POSITIONS"
           ELSE
               DISPLAY "N  WRONG"
           END-IF.
           MOVE 5.5 TO Z1.
           DISPLAY "Z  [" Z1 "]".
           MOVE 12 TO U1.
           DISPLAY "U  [" U1 "]".
           MOVE -12 TO C1 D1.
           DISPLAY "CR [" C1 "]".
           DISPLAY "DB [" D1 "]".
           MOVE 1230 TO E1.
           DISPLAY "E  [" E1 "]".
           MOVE -12.34 TO S1.
           IF S1 = -12.3
               DISPLAY "SV SIGN AND ONE DECIMAL"
           ELSE
               DISPLAY "SV WRONG"
           END-IF.
           MOVE 567 TO P1.
           IF P1 = 500
               DISPLAY "P  TWO SCALING POSITIONS"
           ELSE
               DISPLAY "P  WRONG"
           END-IF.
           STOP RUN.
