      *>--- conformance-case
      *> id: 2002-GR-8_1_1-p10
      *> rules: [2002-GR-8.1.1-p10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 p10 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> With a runtime set that differs from the compile-time set and
      *> an implementor-defined character correspondence, what DISPLAY
      *> output could a program portably show to tell converted literals
      *> from unconverted hexadecimal ones? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARSET1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(5) VALUE "HELLO".
       01 WS-COPY PIC X(5).
       PROCEDURE DIVISION.
           DISPLAY "HELLO"
           MOVE "HELLO" TO WS-COPY
           IF WS-TEXT = "HELLO" AND WS-COPY = WS-TEXT
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFF"
           END-IF
           STOP RUN.
