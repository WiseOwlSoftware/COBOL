      *>--- conformance-case
      *> id: 2002-GR-14_8_7_3-3
      *> rules: [2002-GR-14.8.7.3-3, 2002-SR-14.8.7.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.7.3 GR3: "The number of boolean positions in the
      *> value resulting from the evaluation of boolean-expression-1
      *> is the number of boolean positions in the largest boolean
      *> item referenced in the expression. The resulting value is
      *> moved to the data item referenced by identifier-2 according
      *> to the rules of the MOVE statement." 101 B-OR 00110110 has 8
      *> positions, the shorter operand extended on the right with
      *> zeros (§2002:8.8.2 GR7): 10100000 B-OR 00110110 is 10110110.
      *> The MOVE aligns it at the left (§2002:14.5.8 GR6): zero fill
      *> on the right in 10 positions, truncation on the right in 5.
      *> B-NOT 101 has 3 positions, 010, so in 6 positions it is
      *> 010000; evaluated in the receiver's length it would be
      *> 010111. Each receiver is an elementary boolean item (SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A3 PIC 1(3) VALUE B"101".
       01 A8 PIC 1(8) VALUE B"00110110".
       01 R10 PIC 1(10).
       01 R5 PIC 1(5).
       01 R6 PIC 1(6).
       01 S10 PIC X(10).
       01 S5 PIC X(5).
       01 S6 PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R10 = A3 B-OR A8
           MOVE R10 TO S10
           DISPLAY S10
           COMPUTE R5 = A3 B-OR A8
           MOVE R5 TO S5
           DISPLAY S5
           COMPUTE R6 = B-NOT A3
           MOVE R6 TO S6
           DISPLAY S6
           STOP RUN.
