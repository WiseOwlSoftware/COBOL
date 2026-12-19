      *>--- conformance-case
      *> id: SR-14_9_48_3-5
      *> rules: [SR-14.9.48.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.48.3 SR5 (UNSTRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSTCNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-SRC   PIC X(8) VALUE "ABC,DE,F".
       01 W-A     PIC X(3).
       01 W-B     PIC X(3).
       01 W-C     PIC X(3).
       01 W-CA    PIC 99 VALUE 0.
       01 W-CB    PIC 99 VALUE 0.
       01 W-CC    PIC 99 VALUE 0.
       01 W-TALLY PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING W-SRC DELIMITED BY ","
               INTO W-A COUNT IN W-CA
                    W-B COUNT IN W-CB
                    W-C COUNT IN W-CC
               TALLYING IN W-TALLY
           END-UNSTRING
           DISPLAY "A=" W-A
           DISPLAY "CA=" W-CA
           DISPLAY "CB=" W-CB
           DISPLAY "CC=" W-CC
           DISPLAY "T=" W-TALLY
           STOP RUN.
