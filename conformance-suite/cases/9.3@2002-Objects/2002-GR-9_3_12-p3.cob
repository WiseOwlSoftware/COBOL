      *>--- conformance-case
      *> id: 2002-GR-9_3_12-p3
      *> rules: [2002-GR-9.3.12-p3, 2014-GR-9.3.12-p3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:9.3.12 p3 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. P1.
       END CLASS P1.
       IDENTIFICATION DIVISION.
       CLASS-ID. P2.
       END CLASS P2.
       IDENTIFICATION DIVISION.
       CLASS-ID. CNT USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       PROCEDURE DIVISION.
           ADD 1 TO N.
       END METHOD BUMP.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           MOVE N TO N-E
           DISPLAY N-E.
       END METHOD SHOW.
       END FACTORY.
       END CLASS CNT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CNT
           CLASS P1
           CLASS P2
           CLASS C1 EXPANDS CNT USING P1
           CLASS C2 EXPANDS CNT USING P2.
       PROCEDURE DIVISION.
           INVOKE C1 "BUMP".
           INVOKE C1 "BUMP".
           INVOKE C2 "BUMP".
           INVOKE C1 "SHOW".
           INVOKE C2 "SHOW".
           STOP RUN.
       END PROGRAM MAIN.
