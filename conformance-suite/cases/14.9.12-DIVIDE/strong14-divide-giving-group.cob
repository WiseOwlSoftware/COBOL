      *>--- conformance-case
      *> id: strong14-divide-giving-group
      *> rules: [SR-14.9.12.3-2, 2014-SR-14.9.11.2-2,
      *>    2002-SR-14.8.11.2-2, 1985-SR-VI.6.11.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: strong14-divide-operands-legal
      *> source-format: fixed
      *>---
      *> §2023:14.9.12.3 SR2: "Identifier-3 and identifier-4 shall
      *> reference an elementary data item of category numeric or
      *> numeric-edited." (The 2014 and 2002 DIVIDE statements state
      *> the same, and 1985: "Each identifier must refer to an
      *> elementary numeric item", except after GIVING or REMAINDER,
      *> where numeric edited is allowed too, and "Each literal must be
      *> a numeric literal".) Identifier-3 is a group item, not
      *> elementary. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DIV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 2.
       01 B PIC 99 VALUE 8.
       01 Q PIC 99.
       01 R PIC 99.
       01 QE PIC Z9.
       01 X PIC XX VALUE "12".
       01 G.
           05 G1 PIC 99 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DIVIDE A INTO B.
<<         DIVIDE A INTO B GIVING G REMAINDER R.
           DIVIDE 2 INTO 8 GIVING QE.
           DISPLAY "DIVIDE".
           EXIT PROGRAM.
