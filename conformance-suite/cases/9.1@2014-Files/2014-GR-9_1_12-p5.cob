      *>--- conformance-case
      *> id: 2014-GR-9_1_12-p5
      *> rules: [2014-GR-9.1.12-p5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.1.12 p5 (Files). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r30 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PATEND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pat.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS S
               .
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 RFX PIC X(4).
       WORKING-STORAGE SECTION.
       01 S PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-AT-END.
       D1P.
           DISPLAY "USE " S.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F
           CLOSE F
           OPEN INPUT F
           READ F
               AT END DISPLAY "PHRASE " S
               NOT AT END DISPLAY "NOT"
           END-READ
           CLOSE F
           OPEN INPUT F
           READ F
               NOT AT END DISPLAY "NOT"
           END-READ
           DISPLAY "AFTER " S
           CLOSE F
           STOP RUN.
