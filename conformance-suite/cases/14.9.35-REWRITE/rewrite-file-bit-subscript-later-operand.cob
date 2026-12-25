      *>--- conformance-case
      *> id: rewrite-file-bit-subscript-later-operand
      *> rules: [2002-SR-14.8.33.2-7, 2014-SR-14.9.33.2-6,
      *>    SR-14.9.35.3-7]
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: rewrite-file-bit-subscript-identifier-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.35.3 SR7 a (§2014:14.9.33.2 SR6 and §2002:14.8.33.2
      *> SR7 the same): "subscripting and reference modification in
      *> identifier-1 consist of only fixed-point numeric literals or
      *> arithmetic expressions in which all operands are fixed-point
      *> numeric literals". The first operand of the subscript is a
      *> literal, the second one a data item. Fails when a compiler
      *> looks at the first operand only, or only at a subscript that
      *> is one identifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWBLOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwblop.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 L PIC 9 VALUE 1.
       01 BT.
          05 B9 PIC 1(32) USAGE BIT OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE SPACE TO R.
           WRITE R.
           CLOSE F.
           OPEN I-O F.
           READ F AT END CONTINUE END-READ.
<<         REWRITE FILE F FROM B9(1 + L).
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
