      *>--- conformance-case
      *> id: SR-12_3_7_3-6
      *> rules: [SR-12.3.7.3-6]
      *> accept: {from: 2023}
      *> requires: [A.3-37]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.7.3 SR6 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MNEM2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS TOP-OF-FORM.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "MNEM2OUT.TXT"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           DISPLAY "OPEN " WS-STAT
           MOVE "HEADING LINE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING TOP-OF-FORM
           DISPLAY "WRITE " WS-STAT
           MOVE "DETAIL LINE" TO PRT-REC
           WRITE PRT-REC BEFORE ADVANCING TOP-OF-FORM
           DISPLAY "WRITE " WS-STAT
           CLOSE PRT-FILE
           DISPLAY "CLOSE " WS-STAT
           STOP RUN.
