      *>--- conformance-case
      *> id: single_operand_keeps_31_digits
      *> rules: [2002-GR-8.8.1.3.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.1 GR1: an operand of an arithmetic expression
      *> is converted into a standard intermediate data item, also
      *> in "an arithmetic expression that contains only one operand
      *> and no operator", such as IF (A = 1) and COMPUTE A = B. The
      *> item holds 32 digits, so 31 digits come through unchanged
      *> and two values that differ in the last one are unequal; a
      *> binary floating-point value of either has 17 digits at most.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIDONE.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(31) VALUE 1234567890123456789012345678901.
       01 C PIC 9(31) VALUE 1234567890123456789012345678902.
       01 D PIC 9(31) VALUE 0.
       01 E PIC Z(30)9.
       PROCEDURE DIVISION.
       M-P.
           COMPUTE D = B
           MOVE D TO E
           DISPLAY E
           IF (B = C)
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "UNEQUAL"
           END-IF
           STOP RUN.
