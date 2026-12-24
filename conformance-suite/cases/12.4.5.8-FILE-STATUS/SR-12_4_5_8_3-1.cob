      *>--- conformance-case
      *> id: SR-12_4_5_8_3-1
      *> rules: [SR-12.4.5.8.3-1, 2014-SR-12.4.4.7.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The rule is §2014:12.4.4.7.2 SR1 at 2014.
      *> §2023:12.4.5.8.3 SR1 (FILE STATUS clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:12.4.5.8.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSTAT2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FSTAT2.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          05 WS-TAB PIC X OCCURS 3 TIMES.
          05 WS-STAT PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           DISPLAY "OPEN " WS-STAT
           MOVE "ABCDE" TO F1-REC
           WRITE F1-REC
           DISPLAY "WRITE " WS-STAT
           CLOSE F1
           DISPLAY "CLOSE " WS-STAT
           STOP RUN.
