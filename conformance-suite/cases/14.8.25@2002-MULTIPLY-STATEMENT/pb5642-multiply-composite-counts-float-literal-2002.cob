      *>--- conformance-case
      *> id: pb5642-multiply-composite-counts-float-literal-2002
      *> rules: [2002-SR-14.8.25.2-4, 2002-GR-14.8.25.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5642. §2002:14.8.25.2 SR4: the composite of operands
      *> of MULTIPLY is determined by using all of the operands, and
      *> §2002:14.6.6 SR2a leaves out only an intrinsic function and the
      *> binary and floating-point usages, so a floating-point literal is
      *> counted by the digits of its significand: W is 5 integer and 5
      *> fraction digits, the literal has 28 fraction digits, so the
      *> composite is 5 + 28 = 33 digits, over the 31 of SR2a:
      *> COBOL0805 at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5642-MUL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(5)V9(5) VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MULTIPLY 1.0000000000000000000000000001E0 BY W.
           DISPLAY "W=" W.
           STOP RUN.
