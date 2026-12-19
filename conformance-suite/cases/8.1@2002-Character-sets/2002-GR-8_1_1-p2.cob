      *>--- conformance-case
      *> id: 2002-GR-8_1_1-p2
      *> rules: [2002-GR-8.1.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 p2 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> Literals may contain any characters in the computer's coded
      *> character set used for writing source code, consistent with the
      *> characters the implementor allows for the class of the literal;
      *> what the text leaves to the implementor, which this test does
      *> not show: "consistent with the characters the implementor
      *> allows for the class of the literal" leaves open whether @ # %
      *> { } ~ (outside the COBOL character repertoire) may appear in an
      *> alphanumeric literal, and how they map at runtime; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARSET1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(12) VALUE "Mixed&:_case".
       PROCEDURE DIVISION.
           DISPLAY WS-TEXT
           IF WS-TEXT = "Mixed&:_case"
              DISPLAY "EQUAL"
           ELSE
              DISPLAY "NOT EQUAL"
           END-IF
           DISPLAY "a(b)c;d=e+f"
           STOP RUN.
