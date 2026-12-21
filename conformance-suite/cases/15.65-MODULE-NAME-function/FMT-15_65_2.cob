      *>--- conformance-case
      *> id: FMT-15_65_2
      *> rules: [FMT-15.65.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.65.2 (MODULE-NAME function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:15.65.3 AR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MNFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(256).
       PROCEDURE DIVISION.
           MOVE FUNCTION MODULE-NAME (ACTIVATING) TO WS-NAME
           DISPLAY "ACTIVATING ACCEPTED"
           MOVE FUNCTION MODULE-NAME (CURRENT) TO WS-NAME
           DISPLAY "CURRENT ACCEPTED"
           CALL "MNINNER"
           MOVE FUNCTION MODULE-NAME (STACK) TO WS-NAME
           DISPLAY "STACK ACCEPTED"
           MOVE FUNCTION MODULE-NAME (TOP-LEVEL) TO WS-NAME
           DISPLAY "TOP-LEVEL ACCEPTED"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MNINNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NEST PIC X(256).
       PROCEDURE DIVISION.
           MOVE FUNCTION MODULE-NAME (NESTED) TO WS-NEST
           DISPLAY "NESTED ACCEPTED"
           GOBACK.
       END PROGRAM MNINNER.
       END PROGRAM MNFMT.
