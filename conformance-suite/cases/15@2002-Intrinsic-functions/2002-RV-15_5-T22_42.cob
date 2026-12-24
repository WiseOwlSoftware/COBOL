      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_42
      *> rules: [2002-RV-15.5-T22.42, 2014-RV-15.6-T22.49]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5, table 22, MAX: alphabetic, alphanumeric, index,
      *> integer, national and numeric arguments, a result of the
      *> arguments' type. The alphanumeric sequence is STANDARD-1;
      *> the national one is an alphabet of literals that puts D
      *> first and A last, so the greatest of DB, AB and CA is AB.
      *> The index arguments are in 2002-RV-15_47-T1_3 and
      *> g2-arg-index-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS N"D" N"C" N"B" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       01 W-X PIC X.
       01 WS-D PIC S9V99.
       01 WS-D-E PIC -9.99.
       01 AL-1 PIC A(2) VALUE "AB".
       01 AL-2 PIC A(2) VALUE "CD".
       01 NR PIC N(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ALPHANUMERIC "
               FUNCTION MAX ("APPLE" "PEACH" "GRAPE")
           MOVE FUNCTION MAX (3 9 4) TO W
           MOVE W TO W-X
           DISPLAY "INTEGER " W-X
           COMPUTE WS-D ROUNDED = FUNCTION MAX (-3 1.25 -0.5)
           MOVE WS-D TO WS-D-E
           DISPLAY "NUMERIC " WS-D-E
           DISPLAY "ALPHABETIC " FUNCTION MAX (AL-1 AL-2)
           MOVE FUNCTION MAX (N"DB" N"AB" N"CA") TO NR
           IF NR = N"AB"
               DISPLAY "NATIONAL OK"
           ELSE
               DISPLAY "NATIONAL WRONG"
           END-IF
           STOP RUN.
