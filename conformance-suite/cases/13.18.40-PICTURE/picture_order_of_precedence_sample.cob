      *>--- conformance-case
      *> id: picture_order_of_precedence_sample
      *> rules: [2002-SR-13.16.38.5-p2, 2014-SR-13.18.40.5-p2,
      *>    SR-13.18.40.6-p2, SR-13.18.40.3-16, SR-13.18.40.3-19,
      *>    2002-SR-13.16.38.2-12, 2014-SR-13.18.40.2-13,
      *>    2002-SR-13.16.38.2-15, 2014-SR-13.18.40.2-16]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.6, Table 10, the order of precedence of the
      *> symbols of a picture character-string (§2002 and §2014: the same
      *> table of 13.16.38.5 and 13.18.40.5). Each row has at least one x
      *> that a string here uses.
      *> B, 0, / and the comma after 9: E1; B after X and N: E9, N1. The
      *> point after 9, Z, - and cs: E1, E6 to E8. The + of an exponent
      *> after E, and E after 9: E2. + first and cs after it: E3. + after
      *> 9, CR after cs, cs after 9: E5, E4. cs first and 9 after it: E5.
      *> Z, - and cs after the point: E6 to E8. 9 after S and V, V after
      *> 9 and P, P after 9 and V: F1, F2, F3. 1 after 1: B1. X after B,
      *> N after B: E9, N1.
      *> Control of the tests picture-order-...-flagged, each of which
      *> has one other string in the entry O1.
      *> Fails if a permitted order is refused, or if a string gets
      *> another meaning than its symbols have.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICORDS.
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
       01  O1 PIC 999.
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
