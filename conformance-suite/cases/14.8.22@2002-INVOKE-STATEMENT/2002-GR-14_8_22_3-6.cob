      *>--- conformance-case
      *> id: 2002-GR-14_8_22_3-6
      *> rules: [2002-GR-14.8.22.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.22.3 GR6 (INVOKE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. TCLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SETIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-ARG PIC X(5).
       PROCEDURE DIVISION USING LS-ARG.
           MOVE "AFTER" TO LS-ARG.
           EXIT METHOD.
       END METHOD SETIT.
       END FACTORY.
       END CLASS TCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS TCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ARG PIC X(5) VALUE "BEFOR".
       PROCEDURE DIVISION.
           INVOKE TCLS "SETIT" USING WS-ARG.
           DISPLAY WS-ARG.
           STOP RUN.
       END PROGRAM MAINP.
