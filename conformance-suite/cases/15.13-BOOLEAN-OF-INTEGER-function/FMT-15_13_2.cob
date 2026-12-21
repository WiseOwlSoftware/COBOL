      *>--- conformance-case
      *> id: FMT-15_13_2
      *> rules: [FMT-15.13.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.13.2 (BOOLEAN-OF-INTEGER function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.13.3 AR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(2) VALUE 5.
       01 L PIC 9(2) VALUE 4.
       01 B4 PIC 1(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION BOOLEAN-OF-INTEGER ( N L ) TO B4
           MOVE FUNCTION BOOLEAN-OF-INTEGER (5 4) TO B4
           DISPLAY "FORMAT ACCEPTED"
           STOP RUN.
