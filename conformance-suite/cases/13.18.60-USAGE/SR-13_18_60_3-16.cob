      *>--- conformance-case
      *> id: SR-13_18_60_3-16
      *> rules: [SR-13.18.60.3-16, 2014-FMT-13.18.60.1,
      *>    2014-SR-13.18.60.2-16]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR16 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. COUNTER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING RES.
           INVOKE SELF "NEW" RETURNING RES
           GOBACK.
       END METHOD MAKE.
       END FACTORY.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           MOVE N TO N-E
           DISPLAY "N=" N-E
           GOBACK.
       END METHOD SHOW.
       END OBJECT.
       END CLASS COUNTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS COUNTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE COUNTER.
       PROCEDURE DIVISION.
           INVOKE COUNTER "MAKE" RETURNING OBJ
           IF OBJ = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "MADE"
           END-IF
           INVOKE OBJ "SHOW"
           STOP RUN.
       END PROGRAM MAINPROG.
