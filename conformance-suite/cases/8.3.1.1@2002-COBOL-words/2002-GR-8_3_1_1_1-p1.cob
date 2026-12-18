      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1-p1
      *> rules: [2002-GR-8.3.1.1.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 p1 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDWWIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  USER-SUPPLIED-NAME PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
       FIRST-PARAGRAPH.
           MOVE "HELLO" TO USER-SUPPLIED-NAME
           DISPLAY USER-SUPPLIED-NAME
           PERFORM SECOND-PARAGRAPH
           STOP RUN.
       SECOND-PARAGRAPH.
           DISPLAY "DONE".
