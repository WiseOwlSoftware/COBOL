      *>--- conformance-case
      *> id: GR-11_7_4-4
      *> rules: [GR-11.7.4-4, 2014-GR-11.7.3-1, 2014-GR-11.7.3-4,
      *>    GR-11.7.4-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.7.4 GR4 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "GREET CALLED".
       END METHOD GREET.
       IDENTIFICATION DIVISION.
       METHOD-ID. PART.
       PROCEDURE DIVISION.
           DISPLAY "PART CALLED".
       END METHOD PART.
       END OBJECT.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE GREETER.
       PROCEDURE DIVISION.
           INVOKE GREETER "NEW" RETURNING OBJ
           INVOKE OBJ "GREET"
           INVOKE OBJ "PART"
           INVOKE OBJ "GREET"
           STOP RUN.
       END PROGRAM MAINPROG.
