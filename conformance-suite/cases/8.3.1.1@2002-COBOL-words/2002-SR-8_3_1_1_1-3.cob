      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-3
      *> rules: [2002-SR-8.3.1.1.1-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 SR3 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NAMES1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "NAMES1.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 REC-A PIC X.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 REC-A PIC X VALUE "2".
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "1" TO REC-A OF F1
           DISPLAY REC-A OF F1
           DISPLAY REC-A OF GRP
           CLOSE F1
           STOP RUN.
