      *>--- conformance-case
      *> id: SR-8_3_3_5_3-1
      *> rules: [SR-8.3.3.5.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.5.3 SR1 (National literals). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.3.3.5.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLIM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 9(4).
       01  WS-LEN-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(
               N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" &
               N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" &
               N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" &
               N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" &
               N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" &
               N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA")
             TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           STOP RUN.
