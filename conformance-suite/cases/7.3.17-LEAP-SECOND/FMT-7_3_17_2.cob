      *>--- conformance-case
      *> id: FMT-7_3_17_2
      *> rules: [FMT-7.3.17.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.17.2 (LEAP-SECOND directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:7.3.17.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>LEAP-SECOND
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEAPSEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(2) VALUE 0.
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
           ADD 1 TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "IMPLIED ON " WS-N-E
           STOP RUN.
