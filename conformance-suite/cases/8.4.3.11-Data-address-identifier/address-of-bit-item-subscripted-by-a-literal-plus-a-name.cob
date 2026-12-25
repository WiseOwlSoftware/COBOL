      *>--- conformance-case
      *> id: address-of-bit-item-subscripted-by-a-literal-plus-a-name
      *> rules: [2002-SR-8.4.2.11.2-3, 2014-SR-8.4.2.11.2-4,
      *>    SR-8.4.3.11.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: address-of-bit-item-two-literal-subscripts-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.11.3 SR4 a): "subscripting and reference
      *> modification in identifier-1 consist of only fixed-point
      *> numeric literals or arithmetic expressions in which all
      *> operands are fixed-point numeric literals". In the first
      *> subscript on the marked line the first operand is a literal
      *> and the second one is a data-name.
      *> Fails if a compiler looks at the first operand of the
      *> expression only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108BB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 BT.
          05 R OCCURS 2.
             10 BX PIC 1(8) USAGE BIT OCCURS 3.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET P TO ADDRESS OF BX(1 + I, 1).
           DISPLAY "OK".
           STOP RUN.
