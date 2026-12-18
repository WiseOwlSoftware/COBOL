      *>--- conformance-case
      *> id: 2002-SR-14_8_17_2-1
      *> rules: [2002-SR-14.8.17.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.17.2 SR1 (GOBACK statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "GBTESTF1".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       F1-ERR-P.
           DISPLAY "IN DECLARATIVE"
           GOBACK.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "GOBACK PERMITTED"
           GOBACK.
       MAIN-Q.
           DISPLAY "NOT REACHED".
