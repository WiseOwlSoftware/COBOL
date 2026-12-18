      *>--- conformance-case
      *> id: 2002-SR-14_8_29_2-2-legal
      *> rules: [2002-SR-14.8.29.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.2 SR2 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDINTO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RDINTO.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-REC PIC X(10) VALUE ALL "*".
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "ABCDEFGHIJ" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1 INTO WS-REC
             AT END DISPLAY "EOF1"
           END-READ
           DISPLAY WS-REC
           DISPLAY F1-REC
           MOVE "0123456789" TO WS-REC
           READ F1 INTO WS-REC
             AT END DISPLAY "EOF2"
           END-READ
           DISPLAY WS-REC
           CLOSE F1
           STOP RUN.
