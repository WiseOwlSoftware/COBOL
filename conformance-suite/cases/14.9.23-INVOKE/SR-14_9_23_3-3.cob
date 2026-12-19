      *>--- conformance-case
      *> id: SR-14_9_23_3-3
      *> rules: [SR-14.9.23.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.23.3 SR3 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-N PIC 9(4).
       01 LS-R PIC 9(4).
       PROCEDURE DIVISION USING LS-N RETURNING LS-R.
           COMPUTE LS-R = LS-N * 2
           GOBACK.
       END METHOD TWICE.
       END FACTORY.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 21.
       01 WS-R PIC 9(4) VALUE 0.
       01  WS-R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           INVOKE GREETER "TWICE" USING WS-N RETURNING WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE 7 TO WS-N
           INVOKE GREETER "TWICE" USING WS-N RETURNING WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
       END PROGRAM MAINPROG.
