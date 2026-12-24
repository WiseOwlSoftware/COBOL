      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_46
      *> rules: [2002-RV-15.5-T22.46, 2014-RV-15.6-T22.53]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5, table 22, MIN: alphabetic, alphanumeric, index,
      *> integer, national and numeric arguments, a result of the
      *> arguments' type. The alphanumeric sequence is STANDARD-1;
      *> the national one is an alphabet of literals that puts D
      *> first and A last, so the least of AB, DB and CA is DB. The
      *> index arguments are in 2002-RV-15_51-T1_3-2 and
      *> g2-arg-index-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MINTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS N"D" N"C" N"B" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9.
       01 WS-N-E PIC X.
       01 WS-D PIC S9V99.
       01 WS-D-E PIC -9.99.
       01 AL-1 PIC A(2) VALUE "CD".
       01 AL-2 PIC A(2) VALUE "AB".
       01 NR PIC N(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION MIN (5 3 9) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "INTEGER " WS-N-E
           COMPUTE WS-D ROUNDED = FUNCTION MIN (1.25 -0.5 3)
           MOVE WS-D TO WS-D-E
           DISPLAY "NUMERIC " WS-D-E
           DISPLAY "ALPHANUMERIC " FUNCTION MIN ("B" "A" "C")
           DISPLAY "ALPHABETIC " FUNCTION MIN (AL-1 AL-2)
           MOVE FUNCTION MIN (N"AB" N"DB" N"CA") TO NR
           IF NR = N"DB"
               DISPLAY "NATIONAL OK"
           ELSE
               DISPLAY "NATIONAL WRONG"
           END-IF
           STOP RUN.
