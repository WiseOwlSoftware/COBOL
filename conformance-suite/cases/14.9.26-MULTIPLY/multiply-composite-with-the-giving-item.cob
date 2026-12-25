      *>--- conformance-case
      *> id: multiply-composite-with-the-giving-item
      *> rules: [2002-SR-14.8.25.2-4, 2014-SR-14.9.25.2-4,
      *>    SR-14.9.26.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: multiply-composite-with-the-giving-item-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.25.2 SR4 (§2014:14.9.25.2 SR4, §2023:14.9.26.3
      *> SR4): the composite of operands "is determined by using all of
      *> the operands in the statement", so the item after GIVING
      *> counts too, which it does not in an ADD or SUBTRACT statement.
      *> A and B alone make 9 digits; with C, which has 25 digits after
      *> the decimal point, the composite has 34. The control has 22
      *> there, and 31 in all. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02MCG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(9) VALUE 0.
       01 B PIC 9(9) VALUE 2.
       01 C PIC V9(25).
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MULTIPLY A BY B GIVING C
           MOVE C TO E
           DISPLAY "[" E "]"
           STOP RUN.
