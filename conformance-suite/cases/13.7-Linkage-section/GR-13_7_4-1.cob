      *>--- conformance-case
      *> id: GR-13_7_4-1
      *> rules: [GR-13.7.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.4 GR1 (Linkage section). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.7.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASEDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-B PIC X(5) VALUE "WORLD".
       LINKAGE SECTION.
       01 LB PIC X(5) BASED.
       PROCEDURE DIVISION.
           SET ADDRESS OF LB TO ADDRESS OF WS-A
           DISPLAY LB
           SET ADDRESS OF LB TO ADDRESS OF WS-B
           DISPLAY LB
           MOVE "THERE" TO LB
           DISPLAY WS-B
           DISPLAY WS-A
           STOP RUN.
