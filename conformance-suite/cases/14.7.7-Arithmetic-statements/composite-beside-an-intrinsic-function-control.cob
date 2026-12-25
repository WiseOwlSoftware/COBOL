      *>--- conformance-case
      *> id: composite-beside-an-intrinsic-function-control
      *> rules: [2002-SR-14.6.6-2, 2014-SR-14.7.6-2, SR-14.7.7-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.7.7 SR2 b (§2014:14.7.6 and §2002:14.6.6 likewise):
      *> when an operand is an intrinsic function, "the composite of
      *> all other operands shall not contain more than 31 digits."
      *> The control of composite-beside-an-intrinsic-function: the
      *> composite of A and C has 31 digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503AG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 6.
       01 B PIC 9V9 VALUE 2.
       01 C PIC 9(5) VALUE 2.
       01 R PIC 9(31).
       PROCEDURE DIVISION.
       MAIN-P.
           ADD FUNCTION MAX (1 0) A C GIVING R
           IF R = 9 DISPLAY "OK" ELSE DISPLAY "NOT 9" END-IF
           STOP RUN.
