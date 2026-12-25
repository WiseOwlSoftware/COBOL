      *>--- conformance-case
      *> id: SR-14_9_23_3-9
      *> rules: [SR-14.9.23.3-9, 2014-SR-14.9.22.2-9, 2002-FMT-12.2.7.1,
      *>    2014-FMT-12.3.7.1, 2002-SR-14.8.22.2-10, 2014-SR-14.9.22.2-10,
      *>    SR-14.9.23.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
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
       01  WS-N-E PIC ZZZ9.
       01  LS-N-E PIC ZZZ9.
       LOCAL-STORAGE SECTION.
       01 LS-N PIC 9(4) VALUE 20.
       PROCEDURE DIVISION.
           INVOKE CNTCLS "BUMP" USING BY REFERENCE WS-N
           INVOKE CNTCLS "BUMP" USING BY REFERENCE LS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE LS-N TO LS-N-E
           DISPLAY LS-N-E
           STOP RUN.
       END PROGRAM MAINP.
