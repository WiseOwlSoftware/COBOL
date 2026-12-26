      *>--- conformance-case
      *> id: 2014-SR-14_7_6-2
      *> rules: [2014-SR-14.7.6-2, SR-14.7.7-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-14_7_6-2-control
      *> source-format: fixed
      *>---
      *> §2014:14.7.6 SR2 b (§2023:14.7.7 SR2 b): when an operand is a
      *> floating-point literal, "the composite of all other operands
      *> shall not contain more than 31 digits." The composite of A and
      *> B has 31 digits before the decimal point and one after it.
      *> Fails if a statement with a floating-point literal among its
      *> operands is not checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPBREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 6.
       01 B PIC 9V9 VALUE 2.
       01 C PIC 9(5) VALUE 2.
       01 R PIC 9(31).
       PROCEDURE DIVISION.
       MAIN-P.
<<         ADD 1.0E+0 A B GIVING R
           IF R = 9 DISPLAY "OK" ELSE DISPLAY "NOT 9" END-IF
           STOP RUN.
