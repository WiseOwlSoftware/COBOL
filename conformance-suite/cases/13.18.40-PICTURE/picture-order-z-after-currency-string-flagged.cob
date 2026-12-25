      *>--- conformance-case
      *> id: picture-order-z-after-currency-string-flagged
      *> rules: [2002-SR-13.16.38.5-p2, 2014-SR-13.18.40.5-p2,
      *>    SR-13.18.40.6-p2, SR-13.18.40.3-27, 2002-SR-13.16.38.2-24, 2014-SR-13.18.40.2-25]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The picture
      *>    character-string shows the violation"}
      *> control: picture_order_of_precedence_sample
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.6, Table 10: "An 'x' at an intersection indicates
      *> that the symbol(s) at the top of the column may precede" the
      *> symbol(s) at the left of the row. The row of Z and * left of the
      *> point has no x in the column of cs of a floating string left of
      *> the point; in $$ZZ9 that symbol precedes it. §2002:13.16.38.5
      *> and §2014:13.18.40.5 have the same table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICORD28.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC 9B90/9,9.9.
       01  E2 PIC +9.9E+99.
       01  E3 PIC +$99.9.
       01  E4 PIC 99.9$CR.
       01  E5 PIC $99+.
       01  E6 PIC ZZ.ZZ.
       01  E7 PIC --.--.
       01  E8 PIC $$.$$.
       01  E9 PIC XBX.
       01  F1 PIC S9V9.
       01  F2 PIC 9PPV.
       01  F3 PIC VPP9.
       01  B1 PIC 1(3) USAGE BIT.
       01  N1 PIC NBN USAGE NATIONAL.
       01  G1 PIC -9.9.
       01  G2 PIC ZZ9.
       01  G3 PIC .999.
<<     01  O1 PIC $$ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1234.5 TO E1. DISPLAY "[" E1 "]".
           MOVE 1.5 TO E2. DISPLAY "[" E2 "]".
           MOVE -12.5 TO E3. DISPLAY "[" E3 "]".
           MOVE -12.5 TO E4. DISPLAY "[" E4 "]".
           MOVE 12 TO E5. DISPLAY "[" E5 "]".
           MOVE 1.5 TO E6. DISPLAY "[" E6 "]".
           MOVE -1.5 TO E7. DISPLAY "[" E7 "]".
           MOVE 1.5 TO E8. DISPLAY "[" E8 "]".
           MOVE "AB" TO E9. DISPLAY "[" E9 "]".
           MOVE -1.5 TO F1. MOVE F1 TO G1. DISPLAY "[" G1 "]".
           MOVE 300 TO F2. MOVE F2 TO G2. DISPLAY "[" G2 "]".
           MOVE .007 TO F3. MOVE F3 TO G3. DISPLAY "[" G3 "]".
           MOVE B"101" TO B1.
           IF B1 = B"101" DISPLAY "BOOLEAN" END-IF.
           MOVE N"AB" TO N1.
           IF N1 = N"A B" DISPLAY "NATIONAL" END-IF.
           STOP RUN.
