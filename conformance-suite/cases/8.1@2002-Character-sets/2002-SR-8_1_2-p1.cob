      *>--- conformance-case
      *> id: 2002-SR-8_1_2-p1
      *> rules: [2002-SR-8.1.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.2 p1 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> picture symbols, numeric literals ... and the content of
      *> boolean and hexadecimal literals are defined in the COBOL
      *> character repertoire; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARSET2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC 1(3) VALUE B"101".
       01 WS-ED   PIC 99.9.
       PROCEDURE DIVISION.
           MOVE 12.5 TO WS-ED
           DISPLAY WS-ED
           IF WS-FLAG = B"101"
               DISPLAY "BOOL OK"
           ELSE
               DISPLAY "BOOL BAD"
           END-IF
           STOP RUN.
