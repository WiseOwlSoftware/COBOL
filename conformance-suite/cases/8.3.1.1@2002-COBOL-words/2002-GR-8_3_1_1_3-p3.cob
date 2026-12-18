      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_3-p3
      *> rules: [2002-GR-8.3.1.1.3-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.3 p3 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPTW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           IF A IS GREATER THAN B
               DISPLAY "WITH OPTIONAL"
           END-IF
           IF A GREATER B
               DISPLAY "WITHOUT OPTIONAL"
           END-IF
           STOP RUN.
