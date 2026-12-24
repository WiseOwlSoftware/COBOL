      *>--- conformance-case
      *> id: 2014-FMT-10_6_1
      *> rules: [2014-FMT-10.6.1]
      *> accept: [2014]
      *> requires: [2014-A.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:10.6.1 (COBOL compilation group). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPIN IS COMMON INITIAL PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "INITIAL " K.
           ADD 1 TO K.
           GOBACK.
       END PROGRAM OPIN.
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
       PROCEDURE DIVISION.
       P1.
           COMPUTE R ROUNDED = 2.5.
           DISPLAY "FACTORY " R.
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
       PROCEDURE DIVISION.
       P1.
           COMPUTE R ROUNDED = 2.5.
           DISPLAY "OBJECT " R.
       END METHOD OM.
       END OBJECT.
       END CLASS OPFC.
