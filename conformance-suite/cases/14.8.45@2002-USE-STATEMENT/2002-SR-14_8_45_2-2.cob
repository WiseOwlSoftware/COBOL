      *>--- conformance-case
      *> id: 2002-SR-14_8_45_2-2
      *> rules: [2002-SR-14.8.45.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.45.2 SR2 (USE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEPROG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "USEF1"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       F1-ERR-P.
           DISPLAY "DECL " WS-ST.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "ABCDE" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY "REC " F1-REC
           READ F1
           DISPLAY "AFTER " WS-ST
           CLOSE F1
           STOP RUN.
