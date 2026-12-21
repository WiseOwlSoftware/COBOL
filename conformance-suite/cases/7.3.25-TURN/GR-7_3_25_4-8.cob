      *>--- conformance-case
      *> id: GR-7_3_25_4-8
      *> rules: [GR-7.3.25.4-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.25.4 GR8 (TURN directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:7.3.25.4 GR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNOFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(3).
       PROCEDURE DIVISION.
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       >>TURN EC-OVERFLOW-STRING CHECKING OFF
           STRING "ABCDE" DELIMITED BY SIZE INTO S
           DISPLAY S
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "NONE"
           ELSE
               DISPLAY "RAISED"
           END-IF
           STOP RUN.
