      *>--- conformance-case
      *> id: GR-11_8_4-1
      *> rules: [GR-11.8.4-1, GR-11.1-p2, GR-11.6.1-p1, GR-11.7.1-p1,
      *>    GR-11.8.1-p1, SR-8.10-T2.11, 2014-GR-11.8.3-1,
      *>    2014-SR-8.10-T1.30, 2014-GR-11.1-p2, 2014-GR-11.6-p1,
      *>    2014-GR-11.7-p1, 2014-GR-11.8-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.8.4 GR1 (OBJECT paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.8.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IGreet.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Greet AS "Greet".
       PROCEDURE DIVISION.
       END METHOD Greet.
       END INTERFACE IGreet.
       IDENTIFICATION DIVISION.
       CLASS-ID. Greeter INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IGreet.
       IDENTIFICATION DIVISION.
       OBJECT.
           IMPLEMENTS IGreet.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Greet AS "Greet".
       PROCEDURE DIVISION.
           DISPLAY "HELLO FROM GREETER".
       END METHOD Greet.
       END OBJECT.
       END CLASS Greeter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Greeter
           INTERFACE IGreet.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE OBJECT REFERENCE IGreet.
       PROCEDURE DIVISION.
           INVOKE Greeter "NEW" RETURNING G
           INVOKE G "Greet"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
