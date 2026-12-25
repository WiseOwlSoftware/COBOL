      *>--- conformance-case
      *> id: 2002-GR-8_4_2_5_3-3-2
      *> rules: [2002-GR-8.4.2.5.3-3, 2014-GR-8.4.2.5.3-3,
      *>    GR-8.4.3.5.4-3, 2002-GR-14.7-p2, 2014-GR-14.8-p2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.10, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.5.3 GR3 (Object-view). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-OO-CONFORMANCE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FB
           CLASS FC
           CLASS FX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OFU USAGE OBJECT REFERENCE.
       01 OFB USAGE OBJECT REFERENCE FACTORY OF FB.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-CONFORMANCE.
       H-P.
           DISPLAY "HANDLED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET OFU TO FC.
           SET OFB TO OFU AS FACTORY OF FB.
           INVOKE OFB "WHO".
           DISPLAY "AFTER-FC".
           SET OFU TO FX.
           SET OFB TO OFU AS FACTORY OF FB.
           DISPLAY "AFTER-FX".
           STOP RUN.
       END PROGRAM MAINP.

       IDENTIFICATION DIVISION.
       CLASS-ID. FA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WHOA.
       PROCEDURE DIVISION.
           DISPLAY "FA-FACT".
       END METHOD WHOA.
       END FACTORY.
       END CLASS FA.

       IDENTIFICATION DIVISION.
       CLASS-ID. FB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "FB-FACT".
       END METHOD WHO.
       END FACTORY.
       END CLASS FB.

       IDENTIFICATION DIVISION.
       CLASS-ID. FC INHERITS FROM FA FB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FA
           CLASS FB.
       END CLASS FC.

       IDENTIFICATION DIVISION.
       CLASS-ID. FX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS FX.
