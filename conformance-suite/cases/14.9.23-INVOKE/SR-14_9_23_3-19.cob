      *>--- conformance-case
      *> id: SR-14_9_23_3-19
      *> rules: [SR-14.9.23.3-19]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.23.3 SR19 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.23.3 SR19) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ADDRCLS.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOWIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 T PIC X(5) BASED.
       LINKAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION USING BY VALUE P.
           SET ADDRESS OF T TO P
           DISPLAY T
           MOVE "WORLD" TO T
           GOBACK.
       END METHOD SHOWIT.
       END FACTORY.
       END CLASS ADDRCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ADDRCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           INVOKE ADDRCLS "SHOWIT" USING BY VALUE ADDRESS OF W
           DISPLAY W
           STOP RUN.
       END PROGRAM MAINPROG.
