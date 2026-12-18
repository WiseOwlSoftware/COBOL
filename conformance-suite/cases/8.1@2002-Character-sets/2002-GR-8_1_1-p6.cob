      *>--- conformance-case
      *> id: 2002-GR-8_1_1-p6
      *> rules: [2002-GR-8.1.1-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 p6 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Which program output, if any, does this independence clause
      *> require that some encoding-dependent but otherwise conforming
      *> implementation would not give, given that the excepted cases
      *> are not stated here? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARSET1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT     PIC X(5) VALUE "HELLO".
       01 WS-COPY     PIC X(5).
       01 WS-LEN      PIC 99.
       PROCEDURE DIVISION.
           MOVE WS-TEXT TO WS-COPY
           IF WS-COPY = "HELLO"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           MOVE FUNCTION LENGTH (WS-TEXT) TO WS-LEN
           DISPLAY WS-LEN
           DISPLAY WS-COPY
           STOP RUN.
