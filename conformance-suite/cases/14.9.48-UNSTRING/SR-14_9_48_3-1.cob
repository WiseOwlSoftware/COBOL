      *>--- conformance-case
      *> id: SR-14_9_48_3-1
      *> rules: [SR-14.9.48.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.48.3 SR1 (UNSTRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSDLM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC PIC X(8) VALUE "AB,CD;EF".
       01 WS-A PIC X(4).
       01 WS-B PIC X(4).
       01 WS-C PIC X(4).
       01 WS-T PIC 9 VALUE 0.
       01  WS-T-E PIC X.
       PROCEDURE DIVISION.
           UNSTRING WS-SRC DELIMITED BY "," OR ";"
               INTO WS-A WS-B WS-C
               TALLYING IN WS-T
           END-UNSTRING
           DISPLAY "[" WS-A "]"
           DISPLAY "[" WS-B "]"
           DISPLAY "[" WS-C "]"
           MOVE WS-T TO WS-T-E
           DISPLAY WS-T-E
           STOP RUN.
