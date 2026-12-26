      *>--- conformance-case
      *> id: add_giving_composite_without_second_receiver
      *> rules: [2002-SR-14.8.2.2-1, 2014-SR-14.9.2.2-1, SR-14.9.2.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.2.3 SR1 b) (§2014:14.9.2.2 SR1, §2002:14.8.2.2
      *> SR1): in format 2 the composite of operands is determined
      *> "by using all of the operands in the statement excluding the
      *> data items that follow the word GIVING". When native
      *> arithmetic is in effect, the composite of operands "shall
      *> not contain more than 31 digits" (§2023:14.7.7 SR2).
      *> C has 9 integer digits and B 12 decimal digits, 21 together.
      *> A, the second item after GIVING, has 20 integer digits: with
      *> it there would be 32. A compiler that leaves only the first
      *> item after GIVING out of the composite refuses the
      *> statement.
      *> 1 + 0.5 is 1.5, and both receiving items are integers: 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADGCSR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(20) VALUE 7.
       01 B PIC V9(12) VALUE .5.
       01 C PIC 9(9) VALUE 1.
       01 R PIC 9(9) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD C TO B GIVING R A.
           IF R = 1 DISPLAY "FIRST=1" ELSE DISPLAY "FIRST=WRONG".
           IF A = 1 DISPLAY "SECOND=1" ELSE DISPLAY "SECOND=WRONG".
           STOP RUN.
