      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_9-legal
      *> rules: [2002-RV-15.5-T22.9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5, table 22, CHAR-NATIONAL: an integer argument, a
      *> national result, "Character in position Int1 of the national
      *> program collating sequence". The national program collating
      *> sequence is an alphabet of literals that puts C first, so
      *> position 1 is N"C", and N"A" follows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS N"C" N"A" ALSO N"B" N"D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(1).
       01 N2 PIC N(1).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION CHAR-NATIONAL (1) TO N1
           MOVE FUNCTION CHAR-NATIONAL (2) TO N2
           IF N1 = N"C"
               DISPLAY "POSITION 1 OK"
           ELSE
               DISPLAY "POSITION 1 WRONG"
           END-IF
           IF N2 = N"A"
               DISPLAY "POSITION 2 OK"
           ELSE
               DISPLAY "POSITION 2 WRONG"
           END-IF
           STOP RUN.
