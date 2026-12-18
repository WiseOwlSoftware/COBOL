      *>--- conformance-case
      *> id: 2002-GR-11_8_4_2-3
      *> rules: [2002-GR-11.8.4.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.8.4.2 GR3 (ARITHMETIC clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: What portable, observable output follows from the
      *> implied ARITHMETIC IS NATIVE, when native arithmetic techniques
      *> and intermediate results are implementor-defined? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARITHDEF.
      * NO OPTIONS PARAGRAPH, NO ARITHMETIC CLAUSE: NATIVE APPLIES
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 7.
       01 B PIC 99 VALUE 6.
       01 R PIC 999 VALUE 0.
       01 Q PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           COMPUTE R = A * B + 3
           DISPLAY R
           DIVIDE 2 INTO B GIVING Q
           DISPLAY Q
           ADD A TO B
           DISPLAY B
           STOP RUN.
