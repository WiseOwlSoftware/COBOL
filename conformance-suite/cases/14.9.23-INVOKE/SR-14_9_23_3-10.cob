      *>--- conformance-case
      *> id: SR-14_9_23_3-10
      *> rules: [SR-14.9.23.3-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.23.3 SR10 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. COUNTER.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE N RETURNING R.
           COMPUTE R = N * 2
           ADD 1 TO N
           GOBACK.
       END METHOD TWICE.
       END FACTORY.
       END CLASS COUNTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS COUNTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 21.
       01 WS-R PIC 9(4) VALUE 0.
       01  WS-R-E PIC ZZZ9.
       01  WS-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           INVOKE COUNTER "TWICE" USING BY REFERENCE WS-N
               RETURNING WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
       END PROGRAM MAINP.
