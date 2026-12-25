      *>--- conformance-case
      *> id: alphanumeric-function-as-an-arithmetic-operand
      *> rules: [1985-SR-IV.4.3.8.3.3-3, 2002-GR-15.1-1,
      *>    2014-GR-15.2-1, GR-15.2-1]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "The general rule gives the function its class, and a
      *>    syntax rule of ADD requires a numeric data item"}
      *> control: alphanumeric-function-as-an-arithmetic-operand-control
      *>---
      *> §2023:15.2 item 1 (§2014:15.2, §2002:15.1): "Alphanumeric
      *> functions. These are of the class and category alphanumeric."
      *> Identifier-1 of ADD shall reference a numeric data item
      *> (§2023:14.9.2.3 SR2, §2014:14.9.2.2 SR2, §2002:14.8.2.2 SR2),
      *> so a reference of UPPER-CASE is no operand of ADD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNARTH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "abc".
       01 X PIC X(3) VALUE SPACE.
       01 N PIC 9(3) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         ADD FUNCTION UPPER-CASE(A) TO N
           DISPLAY "OK".
           STOP RUN.
