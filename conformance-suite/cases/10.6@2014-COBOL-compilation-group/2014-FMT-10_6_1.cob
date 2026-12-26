      *>--- conformance-case
      *> id: 2014-FMT-10_6_1
      *> rules: [2014-FMT-10.6.1]
      *> accept: [2014]
      *> requires: [A.3-9]
      *> source-format: fixed
      *>---
      *> §2014:10.6.1 (COBOL compilation group). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> OPRC writes RECURSIVE before COMMON, which the choice
      *> indicators of the format allow. Fails if COMMON must come
      *> first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPFO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OPFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE OPFC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE OPFC "FM".
           INVOKE OPFC "NEW" RETURNING O.
           INVOKE O "OM".
           CALL "OPIN".
           CALL "OPIN".
           CALL "OPRC".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPIN IS COMMON INITIAL PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 1.
       01 K-E PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE K TO K-E.
           DISPLAY "INITIAL " K-E.
           ADD 1 TO K.
           GOBACK.
       END PROGRAM OPIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPRC IS RECURSIVE COMMON PROGRAM.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RECURSIVE COMMON".
           GOBACK.
       END PROGRAM OPRC.
       END PROGRAM OPFO.
       IDENTIFICATION DIVISION.
       CLASS-ID. OPFC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       OPTIONS.
           DEFAULT ROUNDED MODE IS NEAREST-AWAY-FROM-ZERO.
       PROCEDURE DIVISION.
       METHOD-ID. FM.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R PIC 9.
       01 R-E PIC X.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R ROUNDED = 2.5.
           MOVE R TO R-E.
           DISPLAY "FACTORY " R-E.
       END METHOD FM.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       OPTIONS.
           DEFAULT ROUNDED MODE IS TRUNCATION.
       PROCEDURE DIVISION.
       METHOD-ID. OM.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R PIC 9.
       01 R-E PIC X.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R ROUNDED = 2.5.
           MOVE R TO R-E.
           DISPLAY "OBJECT " R-E.
       END METHOD OM.
       END OBJECT.
       END CLASS OPFC.
