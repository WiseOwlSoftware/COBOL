      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-4
      *> rules: [2002-SR-12.2.6.2-4]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR4 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR4: data-name-1 and data-name-2 shall be
      *> described with the GLOBAL clause if the program definition
      *> contains one or more program definitions; SR25 6 digits; SR26 4
      *> characters; what the text leaves to the implementor, which this
      *> test does not show: B.3: 'The CURSOR and CRT STATUS clauses in
      *> the SPECIAL-NAMES paragraph ... are dependent on the
      *> functionality of the processor.' Their effect shows only
      *> through ACCEPT screen. The test also breaks SR25 (9(4) not
      *> 9(6)), SR26 (X(3)) and DISPLAYs numeric items (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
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
       01 CUR-POS PIC 9(6) GLOBAL.
       01 CRT-STAT PIC X(4) GLOBAL.
       01 CUR-TXT PIC X(6) GLOBAL.
       PROCEDURE DIVISION.
           MOVE 1205 TO CUR-POS
           MOVE "0000" TO CRT-STAT
           CALL "INNERP"
           MOVE CUR-POS TO CUR-TXT
           DISPLAY "OUTER " CUR-TXT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           MOVE CUR-POS TO CUR-TXT
           DISPLAY "INNER " CUR-TXT " " CRT-STAT
           MOVE 310 TO CUR-POS
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
