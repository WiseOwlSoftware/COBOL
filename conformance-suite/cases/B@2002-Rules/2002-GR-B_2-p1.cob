      *>--- conformance-case
      *> id: 2002-GR-B_2-p1
      *> rules: [2002-GR-B.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:B.2 p1 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. UNDECIDED: the confirmation pass
      *> asked whether the text decides the outcome: Which listed
      *> element, if any, has an observable required outcome? Being
      *> 'explicitly undefined' means the 2002 text prescribes no result
      *> to witness. Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNDEF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-FLD PIC X(5) VALUE "ABCDE".
       01 B-FLD PIC X(5) VALUE SPACES.
       01 N-FLD PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
           MOVE A-FLD TO B-FLD
           DISPLAY B-FLD
           ADD 5 TO N-FLD
           DISPLAY N-FLD
           STOP RUN.
