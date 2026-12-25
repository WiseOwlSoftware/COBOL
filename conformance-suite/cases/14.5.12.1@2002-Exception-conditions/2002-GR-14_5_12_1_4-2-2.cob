      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_4-2-2
      *> rules: [2002-GR-14.5.12.1.4-2, 2014-GR-14.6.12.1.4-2,
      *>    GR-14.6.13.1.5-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.4 GR2 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCOBJ INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       END FACTORY.
       OBJECT.
       END OBJECT.
       END CLASS EXCOBJ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE EXCOBJ.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT EXCOBJ.
       EXC-PARA.
           IF FUNCTION EXCEPTION-STATUS = "EXCEPTION-OBJECT"
               DISPLAY "STATUS IS EXCEPTION-OBJECT"
           ELSE
               DISPLAY "STATUS IS OTHER"
           END-IF.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "STATUS CLEAR"
           END-IF
           INVOKE EXCOBJ "NEW" RETURNING OBJ
           RAISE OBJ
           IF FUNCTION EXCEPTION-STATUS = "EXCEPTION-OBJECT"
               DISPLAY "STILL EXCEPTION-OBJECT"
           END-IF
           STOP RUN.
       END PROGRAM MAINP.
