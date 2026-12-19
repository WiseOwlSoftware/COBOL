      *>--- conformance-case
      *> id: FMT-15_22_2
      *> rules: [FMT-15.22.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.22.2 (DATE-OF-INTEGER function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:15.22.4 RV2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOIFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE PIC 9(8).
       01 WS-ARG  PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
           MOVE FUNCTION DATE-OF-INTEGER ( WS-ARG ) TO WS-DATE
           DISPLAY "FORMAT ACCEPTED"
           STOP RUN.
