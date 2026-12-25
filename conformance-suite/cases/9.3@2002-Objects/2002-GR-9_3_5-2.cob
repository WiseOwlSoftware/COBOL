      *>--- conformance-case
      *> id: 2002-GR-9_3_5-2
      *> rules: [2002-GR-9.3.5-2, 2014-GR-9.3.6-2, 2014-GR-9.3.1-p2,
      *>    2014-GR-9.3.8.1.1-p1, GR-9.3.6-2, 2002-GR-9.3.7.1.1-p1,
      *>    GR-9.3.6-p4, GR-9.3.6-1, 2002-GR-9.3.5-1, 2014-GR-9.3.6-1,
      *>    GR-9.3.8.2.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:9.3.5 GR2 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> §2023:9.3.6: "if the identified object is a factory object, the
      *> method invocation will resolve to a factory method": FR
      *> references the factory object of GREETER, so its SHOW is the
      *> factory method though the objects have a method SHOW too.
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY SHOW".
       END METHOD SHOW.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "INSTANCE SHOW".
       END METHOD SHOW.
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
       01 FR USAGE OBJECT REFERENCE FACTORY OF GREETER.
       PROCEDURE DIVISION.
           INVOKE GREETER "SHOW"
           INVOKE GREETER "NEW" RETURNING OBJ
           INVOKE OBJ "SHOW"
           SET FR TO GREETER
           INVOKE FR "SHOW"
           STOP RUN.
       END PROGRAM MAINPROG.
