      *>--- conformance-case
      *> id: 2002-SR-14_8_2_2-1
      *> rules: [2002-SR-14.8.2.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.2.2 SR1 (ADD statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: SR1
      *> b): in format 2 the composite of operands excludes "the data
      *> items that follow the word GIVING". DISPLAY C shows an unedited
      *> numeric item, whose device form is the implementor's; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(18) VALUE 1.
       01 B PIC 9(18) VALUE 2.
       01 C PIC 9V9(14) VALUE 0.
       01 E PIC 9.9(14).
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD A B GIVING C.
           MOVE C TO E.
           DISPLAY E.
           STOP RUN.
