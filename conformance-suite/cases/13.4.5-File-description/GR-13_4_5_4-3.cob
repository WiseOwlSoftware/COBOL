      *>--- conformance-case
      *> id: GR-13_4_5_4-3
      *> rules: [GR-13.4.5.4-3, GR-13.4.5.1-p2, GR-13.4.1-p1,
      *>    GR-13.4.5.1-p1, 2014-GR-13.4.4.3-3, 2014-GR-8.4.5.1.5-p1,
      *>    GR-8.4.6.2.6-p1, 2014-GR-13.4.4-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.4 GR3 (File description entry). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "LINOUT.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE IS GLOBAL
           LINAGE IS 10 LINES.
       01  PRT-REC PIC X(20).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           CALL "INNERP"
           CLOSE PRT-FILE
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9(4).
       01  WS-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       INNER-PARA.
           MOVE LINAGE-COUNTER OF PRT-FILE TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "LC=" WS-N-E
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
