      *>--- conformance-case
      *> id: 2014-SR-14_9_11_2-1-3
      *> rules: [SR-14.9.12.3-1, 2014-SR-14.9.11.2-1,
      *>    2002-SR-14.8.11.2-1, 1985-SR-VI.6.11.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: strong14-divide-operands-legal
      *> source-format: fixed
      *>---
      *> §2023:14.9.12.3 SR1: "Identifier-1 and identifier-2 shall
      *> reference an elementary data item of category numeric." (The
      *> 2014 and 2002 DIVIDE statements state the same, and 1985:
      *> "Each identifier must refer to an elementary numeric item",
      *> except after GIVING or REMAINDER, where numeric edited is
      *> allowed too, and "Each literal must be a numeric literal".)
      *> Identifier-2, which the statement without GIVING also divides
      *> into, is numeric edited. Fails if the marked line is accepted
      *> in silence.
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
<<         DIVIDE A INTO QE.
           DIVIDE A INTO B GIVING Q REMAINDER R.
           DIVIDE 2 INTO 8 GIVING QE.
           DISPLAY "DIVIDE".
           EXIT PROGRAM.
