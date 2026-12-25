      *>--- conformance-case
      *> id: strong14-divide-operands-legal
      *> rules: [SR-14.9.12.3-1, 2014-SR-14.9.11.2-1,
      *>    2002-SR-14.8.11.2-1, 1985-SR-VI.6.11.3-1,
      *>    SR-14.9.12.3-2, 2014-SR-14.9.11.2-2,
      *>    2002-SR-14.8.11.2-2, SR-14.9.12.3-3,
      *>    2014-SR-14.9.11.2-3, 2002-SR-14.8.11.2-3,
      *>    1985-SR-VI.6.11.3-2, FMT-14.9.12.2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:14.9.12.3 SR1: "Identifier-1 and identifier-2 shall
      *> reference an elementary data item of category numeric." SR2:
      *> "Identifier-3 and identifier-4 shall reference an elementary
      *> data item of category numeric or numeric-edited." SR3:
      *> "Literal-1 and literal-2 shall be numeric literals." (The 2014
      *> and 2002 DIVIDE statements state the same, and 1985: "Each
      *> identifier must refer to an elementary numeric item", except
      *> after GIVING or REMAINDER, where numeric edited is allowed
      *> too, and "Each literal must be a numeric literal".) The
      *> dividend and divisor are elementary numeric items or numeric
      *> literals, and the receivers after GIVING and REMAINDER are
      *> numeric or numeric edited, also the second of a list. The INTO
      *> and the BY form are used. The control of the flagged tests.
      *> Fails if any DIVIDE statement is refused.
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
           DIVIDE 2 INTO 8 GIVING QE.
           DIVIDE A INTO B Q.
           DIVIDE A INTO B GIVING Q QE.
           DIVIDE B BY A GIVING Q.
           DISPLAY "DIVIDE".
           EXIT PROGRAM.
