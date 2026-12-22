      *>--- conformance-case
      *> id: 2014-SR-13_18_60_2-8
      *> rules: [2014-SR-13.18.60.2-8]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.2 SR8 (USAGE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUSR8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DUSR8C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P USAGE PROGRAM-POINTER.
       01  O USAGE OBJECT REFERENCE DUSR8C.
       01  R PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO NULL.
           INVOKE DUSR8C "NEW" RETURNING O.
           INVOKE O "CHK" USING P.
           MOVE O :: "FN" (P) TO R.
           DISPLAY R.
           STOP RUN.
       END PROGRAM DUSR8.
       IDENTIFICATION DIVISION.
       CLASS-ID. DUSR8C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. CHK.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING A.
       M.
           DISPLAY "CHK".
       END METHOD CHK.
       METHOD-ID. FN.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A USAGE PROGRAM-POINTER.
       01  Z PIC X.
       PROCEDURE DIVISION USING A RETURNING Z.
       M.
           MOVE "M" TO Z.
       END METHOD FN.
       END OBJECT.
       END CLASS DUSR8C.
