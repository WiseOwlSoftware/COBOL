      *>--- conformance-case
      *> id: GR-8_4_3_5_4-6
      *> rules: [GR-8.4.3.5.4-6, GR-9.3.2-p1, 2014-GR-8.4.2.5.3-6,
      *>    2014-GR-9.3.2-p1, 2002-GR-9.3.2-p1, 2002-GR-8.4.2.5.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.5.4 GR6 (Object-view). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.5.4 GR6) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IGREET.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
       END METHOD GREET.
       END INTERFACE IGREET.
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IGREET.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IGREET.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "HELLO".
       END METHOD GREET.
       END OBJECT.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER
           INTERFACE IGREET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       01 IREF USAGE OBJECT REFERENCE IGREET.
       PROCEDURE DIVISION.
           INVOKE GREETER "NEW" RETURNING OBJ.
           SET IREF TO OBJ AS IGREET.
           INVOKE IREF "GREET".
           IF IREF = OBJ
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM MAINP.
