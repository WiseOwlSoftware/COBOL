      *>--- conformance-case
      *> id: SR-14_9_23_3-9
      *> rules: [SR-14.9.23.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.23.3 SR9 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CNTCLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE N.
           ADD 5 TO N
           GOBACK.
       END METHOD BUMP.
       END FACTORY.
       END CLASS CNTCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CNTCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 10.
       LOCAL-STORAGE SECTION.
       01 LS-N PIC 9(4) VALUE 20.
       PROCEDURE DIVISION.
           INVOKE CNTCLS "BUMP" USING BY REFERENCE WS-N
           INVOKE CNTCLS "BUMP" USING BY REFERENCE LS-N
           DISPLAY WS-N
           DISPLAY LS-N
           STOP RUN.
       END PROGRAM MAINP.
