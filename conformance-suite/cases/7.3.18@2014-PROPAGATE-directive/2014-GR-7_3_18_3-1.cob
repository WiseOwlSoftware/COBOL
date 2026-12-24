      *>--- conformance-case
      *> id: 2014-GR-7_3_18_3-1
      *> rules: [2014-GR-7.3.18.3-1, 2014-GR-7.3.18.3-2,
      *>    GR-7.3.21.4-1, GR-7.3.21.4-2, 2002-GR-7.2.17.3-1,
      *>    2002-GR-7.2.17.3-2, 2014-GR-14.9.22.3-7, 2014-GR-7.1-T1.15]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The same rules at the other editions: 2002 7.2.17.3, 2023
      *> 7.3.21.4.
      *> §2014:7.3.18.3 GR1; §2014:7.3.18.3 GR2 (PROPAGATE directive).
      *> An output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND-SUBSCRIPT EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73D2T3M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W73D2C3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE W73D2C3.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
           DISPLAY "M CAUGHT " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
           INVOKE W73D2C3 "NEW" RETURNING S.
           INVOKE S "WORK".
           DISPLAY "M AFTER INVOKE".
           CALL "W73D2T3P".
           DISPLAY "M AFTER CALL".
           STOP RUN.
       END PROGRAM W73D2T3M.
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       CLASS-ID. W73D2C3 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3.
       01 I PIC 99 VALUE 7.
       PROCEDURE DIVISION.
       METHOD-ID. WORK.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "1" TO E(I).
           DISPLAY "WORK AFTER".
           GOBACK.
       END METHOD WORK.
       END OBJECT.
       END CLASS W73D2C3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73D2T3P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "w73d2-t3-no-such-file.dat"
               ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       PROCEDURE DIVISION.
           OPEN INPUT F.
           DISPLAY "P AFTER OPEN".
           GOBACK.
       END PROGRAM W73D2T3P.
