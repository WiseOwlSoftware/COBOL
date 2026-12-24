      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-7
      *> rules: [GR-13.18.60.4-7, 2002-GR-13.16.58.3-7,
      *>    2014-GR-13.18.60.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.3 GR7 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.60.4 GR7 keeps the rule: each character takes one
      *> alphanumeric position. Fails if WS-B is not three characters of
      *> the group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USAGEDSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-GRP.
           05  WS-A  PIC X(3) USAGE DISPLAY VALUE "ABC".
           05  WS-B  PIC 9(3) USAGE IS DISPLAY VALUE 123.
           05  WS-C  PIC X(2) VALUE "YZ".
       01  WS-B-E PIC ZZ9.
       PROCEDURE DIVISION.
           DISPLAY WS-A
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E
           DISPLAY WS-C
           DISPLAY WS-GRP
           STOP RUN.
