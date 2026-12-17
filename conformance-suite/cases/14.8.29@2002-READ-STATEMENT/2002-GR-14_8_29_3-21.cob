      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-21
      *> rules: [2002-GR-14.8.29.3-21]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR21 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDATEND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RDATEND.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D1-P.
           DISPLAY "USE " WS-STAT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "AT END " WS-STAT
               NOT AT END DISPLAY "NOT AT END 1"
           END-READ
           DISPLAY "AFTER " WS-STAT
           CLOSE F1
           OPEN INPUT F1
           READ F1
               NOT AT END DISPLAY "NOT AT END 2"
           END-READ
           DISPLAY "END " WS-STAT
           CLOSE F1
           STOP RUN.
