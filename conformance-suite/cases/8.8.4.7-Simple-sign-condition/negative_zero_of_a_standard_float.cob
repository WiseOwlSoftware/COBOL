      *>--- conformance-case
      *> id: negative_zero_of_a_standard_float
      *> rules: [2014-GR-8.8.4.1.6.3-2, GR-8.8.4.7.4-2]
      *> accept: {from: 2014}
      *> requires: [A.3-17]
      *> source-format: fixed
      *>---
      *> §2014:8.8.4.1.6.3 GR2 and §2023:8.8.4.7.4 GR2: POSITIVE and
      *> NEGATIVE test the sign of the content of a standard
      *> floating-point item, "regardless of whether the content of
      *> that item would evaluate to true in a NUMERIC class test or
      *> a ZERO sign test", and ZERO is true for zero "regardless of
      *> whether the sign of the content of data-name-1 is positive
      *> or negative".
      *> The sign of the literal -0 is negative: an operational sign
      *> is associated with a signed numeric literal (§2014:8.5.1.4),
      *> and the MOVE places it: "When a signed numeric item is the
      *> receiving item, the sign of the numeric value shall be
      *> represented in the receiving operand" (§2014:14.9.24.3 GR6
      *> d) 2. a.; §2023:14.9.25.4 GR6). The format of FLOAT-
      *> BINARY-64 has a zero of each sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGZER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FB USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
       M-P.
           MOVE 2.5 TO FB
           MOVE -0 TO FB
           PERFORM SHOW-FB
           MOVE 2.5 TO FB
           MOVE +0 TO FB
           PERFORM SHOW-FB
           STOP RUN.
       SHOW-FB.
           IF FB IS NEGATIVE
               DISPLAY "NEGATIVE"
           ELSE
               DISPLAY "NOT NEGATIVE"
           END-IF
           IF FB IS ZERO
               DISPLAY "ZERO"
           ELSE
               DISPLAY "NOT ZERO"
           END-IF
           IF FB IS POSITIVE
               DISPLAY "POSITIVE"
           ELSE
               DISPLAY "NOT POSITIVE"
           END-IF.
