      *>--- conformance-case
      *> id: 2002-SR-14_8_45_2-1
      *> rules: [2002-SR-14.8.45.2-1, 2014-SR-14.9.45.2-1,
      *>     SR-14.9.49.3-1, 1985-SR-VII.4.6.3-1, 1985-SR-VIII.4.8.3-1,
      *>     1985-SR-IX.4.8.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2002:14.8.45.2 SR1 (USE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USETEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "USEF1"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
