      *>--- conformance-case
      *> id: GR-14_9_48_4-14
      *> rules: [GR-14.9.48.4-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.48.4 GR14 (UNSTRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSTALLY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC PIC X(8) VALUE "AB,CD,EF".
       01 F1 PIC X(2) VALUE SPACES.
       01 F2 PIC X(2) VALUE SPACES.
       01 F3 PIC X(2) VALUE SPACES.
       01 F4 PIC X(2) VALUE "ZZ".
       01 T PIC 99 VALUE 5.
       01  T-E PIC Z9.
       PROCEDURE DIVISION.
           UNSTRING WS-SRC DELIMITED BY ","
               INTO F1 F2 F3 F4
               TALLYING IN T
           END-UNSTRING
           MOVE T TO T-E
           DISPLAY T-E
           DISPLAY F1 "/" F2 "/" F3 "/" F4
           STOP RUN.
