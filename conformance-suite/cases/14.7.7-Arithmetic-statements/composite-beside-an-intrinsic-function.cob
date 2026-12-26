      *>--- conformance-case
      *> id: composite-beside-an-intrinsic-function
      *> rules: [2002-SR-14.6.6-2, 2014-SR-14.7.6-2, SR-14.7.7-2,
      *>    2002-SR-14.8.2.2-1, 2014-SR-14.9.2.2-1, SR-14.9.2.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: composite-beside-an-intrinsic-function-control
      *> source-format: fixed
      *>---
      *> §2023:14.7.7 SR2 b (§2014:14.7.6 and §2002:14.6.6 likewise):
      *> when an operand is an intrinsic function, "the composite of
      *> all other operands shall not contain more than 31 digits."
      *> The composite of A and B has 32 digits. Fails if a statement
      *> with an intrinsic function among its operands is not checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503AF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 6.
       01 B PIC 9V9 VALUE 2.
       01 C PIC 9(5) VALUE 2.
       01 R PIC 9(31).
       PROCEDURE DIVISION.
       MAIN-P.
<<         ADD FUNCTION MAX (1 0) A B GIVING R
           IF R = 9 DISPLAY "OK" ELSE DISPLAY "NOT 9" END-IF
           STOP RUN.
