      *>--- conformance-case
      *> id: GR-14_9_11_4-8
      *> rules: [GR-14.9.11.4-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.11.4 GR8 (DISPLAY statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the UNDECIDED
      *> drafts (checked against the 2023 text, §2023:14.9.11.4 GR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISPNOUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       01 WS-N PIC 9(3) VALUE 42.
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
           DISPLAY "HELLO".
           MOVE WS-N TO WS-N-E
           DISPLAY WS-A "-" WS-N-E.
           STOP RUN.
