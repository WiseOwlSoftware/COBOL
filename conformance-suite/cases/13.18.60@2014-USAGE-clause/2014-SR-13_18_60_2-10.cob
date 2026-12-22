      *>--- conformance-case
      *> id: 2014-SR-13_18_60_2-10
      *> rules: [2014-SR-13.18.60.2-10]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.2 SR10 (USAGE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18a by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUSR10.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DUSR10C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P USAGE INDEX.
       01  T.
           05  E PIC X OCCURS 5 TIMES INDEXED BY I.
       01  O USAGE OBJECT REFERENCE DUSR10C.
       01  R PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET I TO 2.
           SET P TO I.
           INVOKE DUSR10C "NEW" RETURNING O.
           INVOKE O "CHK" USING P.
           MOVE O :: "FN" (P) TO R.
           DISPLAY R.
           STOP RUN.
       END PROGRAM DUSR10.
       IDENTIFICATION DIVISION.
       CLASS-ID. DUSR10C INHERITS FROM BASE.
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
       01  A USAGE INDEX.
       PROCEDURE DIVISION USING A.
       M.
           DISPLAY "CHK".
       END METHOD CHK.
       METHOD-ID. FN.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A USAGE INDEX.
       01  Z PIC X.
       PROCEDURE DIVISION USING A RETURNING Z.
       M.
           MOVE "M" TO Z.
       END METHOD FN.
       END OBJECT.
       END CLASS DUSR10C.
