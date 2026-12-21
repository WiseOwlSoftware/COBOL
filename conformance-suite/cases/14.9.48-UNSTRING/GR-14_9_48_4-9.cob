      *>--- conformance-case
      *> id: GR-14_9_48_4-9
      *> rules: [GR-14.9.48.4-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.48.4 GR9 (UNSTRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSDLM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC   PIC X(10) VALUE "AB+-CD-+EF".
       01 WS-A     PIC X(8).
       01 WS-B     PIC X(8).
       01 WS-CA    PIC 9(2) VALUE 0.
       01 WS-CB    PIC 9(2) VALUE 0.
       01  WS-CA-E PIC Z9.
       01  WS-CB-E PIC Z9.
       PROCEDURE DIVISION.
           UNSTRING WS-SRC DELIMITED BY "-+"
               INTO WS-A COUNT IN WS-CA
                    WS-B COUNT IN WS-CB
           END-UNSTRING
           DISPLAY "[" WS-A "]"
           DISPLAY "[" WS-B "]"
           MOVE WS-CA TO WS-CA-E
           DISPLAY WS-CA-E
           MOVE WS-CB TO WS-CB-E
           DISPLAY WS-CB-E
           STOP RUN.
