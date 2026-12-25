      *>--- conformance-case
      *> id: occurs-integer-floating-literal
      *> rules: [SR-5.5-1, 2014-SR-5.5-1, 2002-SR-5.4-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: occurs-integer-floating-literal-control
      *> source-format: fixed
      *>---
      *> §2023:5.5 SR1 (§2014:5.5 SR1, §2002:5.4 SR1): integer-n "refers
      *> to a fixed-point integer literal". The literal of the marked
      *> entry is a floating-point literal; its value, 2, is a whole
      *> number.
      *> Fails if the marked entry is accepted in silence because of its
      *> value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCFLOAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
<<        05 E PIC X OCCURS 2.0E0 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO E (1).
           MOVE "B" TO E (2).
           DISPLAY T.
           STOP RUN.
