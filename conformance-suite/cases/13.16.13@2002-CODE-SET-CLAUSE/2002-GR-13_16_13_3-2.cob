      *>--- conformance-case
      *> id: 2002-GR-13_16_13_3-2
      *> rules: [2002-GR-13.16.13.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.13.3 GR2 (CODE-SET clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A1 IS STANDARD-1
           ALPHABET A2 IS STANDARD-2.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "CSFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
           SELECT IN-FILE ASSIGN TO "CSFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE
           CODE-SET IS A1.
       01  OUT-REC         PIC X(10).
       FD  IN-FILE
           CODE-SET IS A2.
       01  IN-REC          PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT         PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           DISPLAY "OPEN OUT " WS-STAT
           MOVE "HELLO 123" TO OUT-REC
           WRITE OUT-REC
           CLOSE OUT-FILE
           OPEN INPUT IN-FILE
           DISPLAY "OPEN IN " WS-STAT
           READ IN-FILE
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY "REC=" IN-REC "|"
           CLOSE IN-FILE
           STOP RUN.
