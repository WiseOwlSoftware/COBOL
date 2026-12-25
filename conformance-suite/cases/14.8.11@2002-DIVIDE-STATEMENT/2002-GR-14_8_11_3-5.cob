      *>--- conformance-case
      *> id: 2002-GR-14_8_11_3-5
      *> rules: [2002-GR-14.8.11.3-5, 2014-GR-14.9.11.3-5,
      *>    GR-14.9.12.4-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.11.3 GR5 (§2014:14.9.11.3 GR5, §2023:14.9.12.4 GR5):
      *> "The initial evaluation is determining the divisor and
      *> determining the dividend", and then the quotient is formed and
      *> stored in each identifier-3.
      *> In the first statement the divisor A is itself the first
      *> receiver: C is 10 / 2 = 5 like A, not 10 / 5 = 2, and B keeps
      *> 10. In the second one the dividend B is the first receiver: C
      *> is 5 like B, not 5 / 2 = 2.
      *> Fails if an operand is determined again after the first
      *> quotient is stored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 2.
       01 B PIC 99 VALUE 10.
       01 C PIC 99 VALUE 0.
       01  A-E PIC Z9.
       01  C-E PIC Z9.
       01  B-E PIC Z9.
       PROCEDURE DIVISION.
           DIVIDE A INTO B GIVING A C
           MOVE A TO A-E
           DISPLAY A-E
           MOVE C TO C-E
           DISPLAY C-E
           MOVE B TO B-E
           DISPLAY B-E
           MOVE 2 TO A
           MOVE 0 TO C
           DIVIDE A INTO B GIVING B C
           MOVE B TO B-E
           DISPLAY B-E
           MOVE C TO C-E
           DISPLAY C-E
           STOP RUN.
