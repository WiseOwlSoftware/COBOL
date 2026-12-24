      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_3-p1
      *> rules: [2002-GR-9.3.7.1.3-p1, 2014-GR-9.3.8.1.3-p1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:9.3.7.1.3 p1 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "GREETER CALLED".
       END METHOD GREET.
       END FACTORY.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       CLASS-ID. HOLDER USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. RUN-IT.
       PROCEDURE DIVISION.
           INVOKE T "GREET".
       END METHOD RUN-IT.
       END FACTORY.
       END CLASS HOLDER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER
           CLASS HOLDER
           CLASS GHOLDER EXPANDS HOLDER USING GREETER.
       PROCEDURE DIVISION.
           INVOKE GHOLDER "RUN-IT".
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM MAINPROG.
