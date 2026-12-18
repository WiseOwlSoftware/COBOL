      *>--- conformance-case
      *> id: 2002-GR-8_1_1-p5
      *> rules: [2002-GR-8.1.1-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 p5 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Does this implementation recognize mixed alphanumeric and
      *> national data in alphanumeric items, and what general rules
      *> (MOVE, comparison, length) has the implementor specified for
      *> such content? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIXCHR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ALNUM   PIC X(5) VALUE "ABCDE".
       01  WS-COPY    PIC X(5).
       01  WS-LEN     PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-ALNUM TO WS-COPY
           MOVE FUNCTION LENGTH(WS-COPY) TO WS-LEN
           DISPLAY WS-COPY
           DISPLAY WS-LEN
           IF WS-COPY = "ABCDE"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
