      *>--- conformance-case
      *> id: 2002-GR-14_5_6-7
      *> rules: [2002-GR-14.5.6-7]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:14.5.6 GR7 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Which locale is current at program start, and what LC_COLLATE
      *> ordering does it or any named locale define? Without that, no
      *> portable program can show which locale's collation
      *> LOCALE-COMPARE used. Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X.
       01 A PIC X(5) VALUE "Hello".
       01 B PIC X(5) VALUE "Hello".
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-COMPARE(A, B) TO R
           DISPLAY R
           MOVE FUNCTION LOCALE-COMPARE("ABC", "ABC") TO R
           DISPLAY R
           STOP RUN.
