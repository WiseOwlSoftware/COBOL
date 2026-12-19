      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1-p1-legal
      *> rules: [2002-SR-8.3.1.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1 p1 (Character-strings). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: Each
      *> character of a COBOL word ... selected from ... basic letters,
      *> basic digits, extended letters, ... hyphen and underscore; not
      *> more than 31 characters; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COBWORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS_ITEM-WITH-UNDERSCORE_AND-31C PIC X(5) VALUE "HELLO".
       01 A_B PIC 9(3) VALUE 122.
       01 A_B-OUT PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN_PARA.
           DISPLAY WS_ITEM-WITH-UNDERSCORE_AND-31C
           ADD 1 TO A_B
           MOVE A_B TO A_B-OUT
           DISPLAY A_B-OUT
           STOP RUN.
