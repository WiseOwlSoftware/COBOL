      *>--- conformance-case
      *> id: multiply_composite_unlimited_under_standard_arithmetic
      *> rules: [2002-SR-14.8.25.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.25.2 SR4: "When native arithmetic is in effect, the
      *> composite of operands described in 14.6.6, Arithmetic
      *> statements, is determined by using all of the operands in the
      *> statement." Under standard arithmetic there is no composite.
      *> A has 20 digits before the decimal point and B 20 after it: 40,
      *> above the 31 that native arithmetic allows. 3 * 0.5 is 1.5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MPYCSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(20) VALUE 3.
       01  B PIC V9(20) VALUE 0.5.
       01  C PIC 9.9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MULTIPLY A BY B GIVING C
           DISPLAY C
           STOP RUN.
