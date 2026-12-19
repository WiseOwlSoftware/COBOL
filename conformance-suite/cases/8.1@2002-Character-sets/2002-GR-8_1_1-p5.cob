      *>--- conformance-case
      *> id: 2002-GR-8_1_1-p5
      *> rules: [2002-GR-8.1.1-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 p5 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> an implementor may recognize a combination of characters from
      *> the computer's alphanumeric ... and national coded character
      *> set in ... data items of category alphanumeric; what the text
      *> leaves to the implementor, which this test does not show: 8.1.1
      *> p5: 'an implementor may recognize' mixed alphanumeric and
      *> national data and 'the implementor shall specify any applicable
      *> general rules': whether mixed data exists, and its rules, are
      *> the implementor's; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIXCHR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ALNUM   PIC X(5) VALUE "ABCDE".
       01  WS-COPY    PIC X(5) VALUE SPACES.
       01  WS-LEN-ED  PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-ALNUM TO WS-COPY
           MOVE FUNCTION LENGTH(WS-COPY) TO WS-LEN-ED
           DISPLAY WS-COPY
           DISPLAY WS-LEN-ED
           IF WS-COPY = "ABCDE"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
