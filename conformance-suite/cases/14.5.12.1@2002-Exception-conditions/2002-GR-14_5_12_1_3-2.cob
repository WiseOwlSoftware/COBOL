      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_3-2
      *> rules: [2002-GR-14.5.12.1.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.3 GR2 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCNOT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "EXCF.DAT"
               ORGANIZATION SEQUENTIAL
               FILE STATUS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-AT-END.
       D1P.
           DISPLAY "DECL".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F
           CLOSE F
           OPEN INPUT F
           READ F
               NOT AT END DISPLAY "NOT"
           END-READ
           DISPLAY "AFTER"
           CLOSE F
           STOP RUN.
