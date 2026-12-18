      *>--- conformance-case
      *> id: 2002-GR-B_1-p1
      *> rules: [2002-GR-B.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:B.1 p1 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. UNDECIDED: the confirmation pass
      *> asked whether the text decides the outcome: Which observable
      *> behaviour of a conforming program, if any, does B.1's
      *> classification of implementor-defined elements govern? Does it
      *> bind only user documentation, which no program run can show?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPLDEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 123.
       01 B PIC 9(3).
       PROCEDURE DIVISION.
           ADD 1 TO A GIVING B
           DISPLAY B
           DISPLAY "DONE"
           STOP RUN.
