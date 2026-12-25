      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_1-4-legal
      *> rules: [2002-SR-14.7.1.2.1-4, 2014-SR-14.8.1.2.1-4,
      *>    2002-SR-8.10-T1.38]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.7.1.2.1 SR4 (Elementary items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           IF P = SELF
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF.
       END METHOD TAKE.
       END OBJECT.
       END CLASS C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE C ONLY.
       PROCEDURE DIVISION.
           INVOKE C "NEW" RETURNING OBJ
           INVOKE OBJ "TAKE" USING OBJ
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
