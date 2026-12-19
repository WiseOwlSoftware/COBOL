      *>--- conformance-case
      *> id: SR-8_4_2_2_3-9
      *> rules: [SR-8.4.2.2.3-9]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.2.2.3 SR9 (Qualification). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LCQ1.TXT".
           SELECT F2 ASSIGN TO "LCQ2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 REPORT IS R1.
       FD  F2 REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  W-N PIC 9.
       01  W-N-E PIC X.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "ONE".
       RD  R2.
       01  D2 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2
           INITIATE R1 R2
           GENERATE D1
           GENERATE D1
           GENERATE D2
           MOVE LINE-COUNTER OF R1 TO W-N
           MOVE W-N TO W-N-E
           DISPLAY "R1 " W-N-E
           MOVE LINE-COUNTER OF R2 TO W-N
           MOVE W-N TO W-N-E
           DISPLAY "R2 " W-N-E
           TERMINATE R1 R2
           CLOSE F1 F2
           STOP RUN.
