      *>--- conformance-case
      *> id: SR-14_9_23_3-11
      *> rules: [SR-14.9.23.3-11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.23.3 SR11 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Doubler.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Twice AS "Twice".
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END METHOD Twice.
       END FACTORY.
       END CLASS Doubler.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Doubler.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 21.
       01 WS-R PIC 9(4) VALUE 0.
       01  WS-R-E PIC ZZZ9.
       01  LS-R-E PIC ZZZ9.
       LOCAL-STORAGE SECTION.
       01 LS-N PIC 9(4) VALUE 50.
       01 LS-R PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           INVOKE Doubler "Twice" USING WS-N RETURNING WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           INVOKE Doubler "Twice" USING LS-N RETURNING LS-R
           MOVE LS-R TO LS-R-E
           DISPLAY LS-R-E
           STOP RUN.
       END PROGRAM MAINPROG.
