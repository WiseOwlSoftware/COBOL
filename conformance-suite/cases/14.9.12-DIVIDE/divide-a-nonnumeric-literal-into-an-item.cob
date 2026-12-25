      *>--- conformance-case
      *> id: divide-a-nonnumeric-literal-into-an-item
      *> rules: [SR-14.9.12.3-3, 2014-SR-14.9.11.2-3,
      *>    2002-SR-14.8.11.2-3, 1985-SR-VI.6.11.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: strong14-divide-operands-legal
      *> source-format: fixed
      *>---
      *> §2023:14.9.12.3 SR3: "Literal-1 and literal-2 shall be numeric
      *> literals." (The 2014 and 2002 DIVIDE statements state the
      *> same, and 1985: "Each identifier must refer to an elementary
      *> numeric item", except after GIVING or REMAINDER, where numeric
      *> edited is allowed too, and "Each literal must be a numeric
      *> literal".) Literal-1 is an alphanumeric literal, in
      *> format 1. Fails if the literals are checked in the formats
      *> with GIVING only.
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
           DIVIDE A INTO B GIVING Q REMAINDER R.
<<         DIVIDE "2" INTO B.
           DISPLAY "DIVIDE".
           EXIT PROGRAM.
