      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_4-2
      *> rules: [2002-GR-14.5.12.1.4-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.4 GR2 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: When the last exception status indicates that an
      *> exception object (not an EC- exception-name) was raised, does
      *> FUNCTION EXCEPTION-STATUS return a non-space value, or spaces
      *> as when no exception-name applies? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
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
           IF FUNCTION EXCEPTION-STATUS NOT = SPACES
               DISPLAY "STATUS SET"
           ELSE
               DISPLAY "STATUS EMPTY"
           END-IF
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           INVOKE EXCOBJ "NEW" RETURNING OBJ
           RAISE OBJ
           DISPLAY "AFTER RAISE"
           STOP RUN.
       END PROGRAM MAINP.
