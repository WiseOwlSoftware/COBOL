      *>--- conformance-case
      *> id: 2002-GR-3_1_8-2
      *> rules: [2002-GR-3.1.8-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:3.1.8 GR2 (A conforming implementation). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: Which program output does GR2 itself decide, given
      *> that it only permits non-standard behavior for optional
      *> elements without a claim, an implementor choice? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONF01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 125.
       01 B PIC 9(3) VALUE 17.
       01 C PIC 9(4).
       01 D PIC ZZZ9.
       PROCEDURE DIVISION.
           ADD A B GIVING C
           MOVE C TO D
           DISPLAY "C=" C
           DISPLAY "D=" D
           STOP RUN.
