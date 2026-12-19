      *>--- conformance-case
      *> id: SR-14_9_23_3-18
      *> rules: [SR-14.9.23.3-18]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.23.3 SR18 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OMITCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           INVOKE OMITCLS "SHOW" USING OMITTED
           INVOKE OMITCLS "SHOW" USING W
           STOP RUN.
       END PROGRAM MAINPG.
       IDENTIFICATION DIVISION.
       CLASS-ID. OMITCLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OMITCLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(5).
       PROCEDURE DIVISION USING OPTIONAL P.
           IF P IS OMITTED
               DISPLAY "OMITTED"
           ELSE
               DISPLAY P
           END-IF
           GOBACK.
       END METHOD SHOW.
       END FACTORY.
       END CLASS OMITCLS.
