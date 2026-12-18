      *>--- conformance-case
      *> id: 2002-GR-8_1_2_1-5
      *> rules: [2002-GR-8.1.2.1-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.2.1 GR5 (COBOL character repertoire). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: Which COBOL repertoire characters lack a graphic
      *> in this implementation, and which substitute graphics, if any,
      *> has the implementor specified for them? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPCHK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 7.
       01 B PIC 9(4) VALUE 3.
       01 R PIC 9(4).
       01 S PIC X(6) VALUE "QWERTY".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = (A + B) * 2 - A / 7 + B ** 2.
           DISPLAY R.
           IF A > B AND B < A AND A >= 7 AND B <= 3 AND A NOT = B
              DISPLAY "REL-OK"
           ELSE
              DISPLAY "REL-BAD"
           END-IF.
           DISPLAY S(2:3).
           STOP RUN.
