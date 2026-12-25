      *>--- conformance-case
      *> id: figurative_constant_shifted
      *> rules: [GR-8.3.3.6.4-3, GR-8.8.2-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 rule 9: the result of a boolean shift operation has
      *> "the number of boolean positions of the first item referenced
      *> in that operation". The first operand gets no length from the
      *> operation, so ZERO has one position and ALL B"10" two
      *> (§2023:8.3.3.6.4 GR3 b and c), and so have their B-NOT: 1, 01.
      *> B-NOT is evaluated before the shift (rule 7 b).
      *> Line 1: 1 shifted right by one place loses its digit: 0, stored
      *> as 0000. A constant as long as the receiver gives 0111.
      *> Line 2: 01 turned left by one place is 10, stored as 1000. A
      *> constant as long as the receiver gives 1010.
      *> Line 3: 0 shifted left is 0; beside 1111, B-XOR gives 1111.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CFIGSH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) VALUE B"1111".
       01 R PIC 1(4).
       01 X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = B-NOT ZERO B-SHIFT-R 1
           MOVE R TO X
           DISPLAY "1 " X
           COMPUTE R = B-NOT ALL B"10" B-SHIFT-LC 1
           MOVE R TO X
           DISPLAY "2 " X
           COMPUTE R = (ZERO B-SHIFT-L 1) B-XOR A
           MOVE R TO X
           DISPLAY "3 " X
           STOP RUN.
