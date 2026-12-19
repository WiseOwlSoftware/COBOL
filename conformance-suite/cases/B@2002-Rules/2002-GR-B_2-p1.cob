      *>--- conformance-case
      *> id: 2002-GR-B_2-p1
      *> rules: [2002-GR-B.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:B.2 p1 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from written and run by
      *> the review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: B.2 item 20: without a VALUE
      *> clause a WORKING-STORAGE item's initial value is undefined;
      *> every item read here has a VALUE. But DISPLAY N-FLD shows an
      *> unedited numeric item; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNDEF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-FLD PIC X(5) VALUE "ABCDE".
       01 B-FLD PIC X(5) VALUE SPACES.
       01 N-FLD PIC 9(3) VALUE 7.
       01 N-EDT PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE A-FLD TO B-FLD
           DISPLAY B-FLD
           ADD 5 TO N-FLD
           MOVE N-FLD TO N-EDT
           DISPLAY N-EDT
           STOP RUN.
