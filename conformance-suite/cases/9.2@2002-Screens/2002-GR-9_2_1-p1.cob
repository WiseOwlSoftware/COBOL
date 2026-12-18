      *>--- conformance-case
      *> id: 2002-GR-9_2_1-p1
      *> rules: [2002-GR-9.2.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.1 p1 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Since a screen column maps to one alphanumeric character but to
      *> national characters only by implementor rule, what output to a
      *> standard device could witness it? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRCOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT   PIC X(10) VALUE "HELLO".
       01 WS-START  PIC 99 VALUE 5.
       01 WS-END    PIC 99.
       01 WS-LEN    PIC 99.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(WS-TEXT) TO WS-LEN
           COMPUTE WS-END = WS-START + WS-LEN - 1
           DISPLAY "LEN " WS-LEN
           DISPLAY "COLS " WS-START "-" WS-END
           STOP RUN.
