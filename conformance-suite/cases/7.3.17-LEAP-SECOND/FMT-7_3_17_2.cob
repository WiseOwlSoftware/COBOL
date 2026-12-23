      *>--- conformance-case
      *> id: FMT-7_3_17_2
      *> rules: [FMT-7.3.17.2, 2014-FMT-7.3.15.1, 2002-FMT-7.2.14.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.17.2 (LEAP-SECOND directive; §2014:7.3.15.1 and
      *> §2002:7.2.14.1 print the same format): ON is not underlined,
      *> so the directive is complete without it and ON is implied. The
      *> program must translate and run and DISPLAY exactly the lines
      *> its .out holds. Placed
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
