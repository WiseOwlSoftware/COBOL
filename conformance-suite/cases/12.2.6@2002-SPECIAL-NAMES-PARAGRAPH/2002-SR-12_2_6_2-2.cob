      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-2
      *> rules: [2002-SR-12.2.6.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR2 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * CLASS WITH SPECIAL-NAMES IN INSTANCE DEFINITION
       IDENTIFICATION DIVISION.
       CLASS-ID. CRTCLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CRT PIC X(4) VALUE "0000".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWIT.
       PROCEDURE DIVISION.
           DISPLAY "CRT STATUS " WS-CRT
           EXIT METHOD.
       END METHOD SHOWIT.
       END OBJECT.
       END CLASS CRTCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CRTCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CRTCLS.
       PROCEDURE DIVISION.
           INVOKE CRTCLS "NEW" RETURNING OBJ
           INVOKE OBJ "SHOWIT"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
