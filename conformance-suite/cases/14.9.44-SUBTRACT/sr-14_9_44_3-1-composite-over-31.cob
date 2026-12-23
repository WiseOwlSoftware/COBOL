*>--- conformance-case
*> id: sr-14_9_44_3-1-composite-over-31
*> rules: [SR-14.9.44.3-1, 2002-SR-14.8.40.2-1]
*> source-format: free
*> portable: unverified
*>---
      *> 2023:14.9.44.3 SR1 (2014:14.9.40.2; 2002:14.8.40.2): the composite of format 1 uses "all of the operands in the statement", and
      *> that of format 3 "the two corresponding operands for each separate pair"; a composite has at most 31 digits.
      *> A (V9(14)) with B (9(18)) is 32 digits; the pair K is 10 + 25 = 35 digits. Both statements are refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR14944R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC V9(14).
       01 B PIC 9(18).
       01 G1.
          05 K PIC 9(10).
       01 G2.
          05 K PIC V9(25).
       PROCEDURE DIVISION.
           SUBTRACT A FROM B
           SUBTRACT CORRESPONDING G1 FROM G2
           STOP RUN.
