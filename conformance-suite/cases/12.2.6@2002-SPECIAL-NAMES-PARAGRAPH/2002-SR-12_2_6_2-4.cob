      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-4
      *> rules: [2002-SR-12.2.6.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR4 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS CUR-POS
           CRT STATUS IS CRT-STAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CUR-POS PIC 9(4) GLOBAL.
       01 CRT-STAT PIC X(3) GLOBAL.
       PROCEDURE DIVISION.
           MOVE 1205 TO CUR-POS
           MOVE "000" TO CRT-STAT
           CALL "INNERP"
           DISPLAY "OUTER " CUR-POS
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           DISPLAY "INNER " CUR-POS " " CRT-STAT
           MOVE 0310 TO CUR-POS
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
