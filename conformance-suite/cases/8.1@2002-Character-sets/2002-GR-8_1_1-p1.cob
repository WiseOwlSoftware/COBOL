      *>--- conformance-case
      *> id: 2002-GR-8_1_1-p1
      *> rules: [2002-GR-8.1.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 p1 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Does this definition of the computer's coded character set
      *> require any observable program behavior, given that the 2002
      *> text leaves to the implementor which characters the set
      *> contains and how they are encoded? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARSET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(5) VALUE "HELLO".
       01 WS-COPY PIC X(5).
       PROCEDURE DIVISION.
           MOVE WS-TEXT TO WS-COPY
           DISPLAY WS-COPY
           IF WS-COPY = "HELLO"
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
