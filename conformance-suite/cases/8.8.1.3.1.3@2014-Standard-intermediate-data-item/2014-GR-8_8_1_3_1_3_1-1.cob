      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_1_3_1-1
      *> rules: [2014-GR-8.8.1.3.1.3.1-1]
      *> accept: [2014]
      *> requires: [A.3-10, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.1.3.1 item 1: if INTERMEDIATE ROUNDING IS
      *> NEAREST-AWAY-FROM-ZERO "is specified or implied", a standard
      *> intermediate data item is rounded to 31 digits "When a
      *> standard intermediate data item is compared except when the
      *> comparison is among the arguments of an intrinsic function,
      *> in which case it shall not be rounded and all 32 digits shall
      *> be used."
      *> A + .5 has 32 digits and is midway between A, which ends in
      *> 2, and B, which ends in 3. Away from zero it is B, in the
      *> first program, which has no INTERMEDIATE ROUNDING clause, and
      *> in the second, which has it. The nearest even value would be
      *> A, and all 32 digits compared would equal neither. 1 / K has
      *> 32 threes, the literal 31: among the arguments of ORD-MAX the
      *> quotient is the greater, the second one, and in the condition
      *> it is rounded and equal to the literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNA.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 1000000000000000000000000000002.
       01 B PIC 9(31) VALUE 1000000000000000000000000000003.
       PROCEDURE DIVISION.
       MAIN-P.
           IF A + .5 = B DISPLAY "IMPLIED EQ-B"
           ELSE DISPLAY "IMPLIED NE-B" END-IF
           IF A + .5 = A DISPLAY "IMPLIED EQ-A"
           ELSE DISPLAY "IMPLIED NE-A" END-IF
           CALL "SGNASP"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNASP.
       OPTIONS.
           ARITHMETIC IS STANDARD
           INTERMEDIATE ROUNDING IS NEAREST-AWAY-FROM-ZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 1000000000000000000000000000002.
       01 B PIC 9(31) VALUE 1000000000000000000000000000003.
       01 K PIC 9 VALUE 3.
       01 R PIC 9.
       01 R-E PIC X.
       PROCEDURE DIVISION.
       SUB-P.
           IF A + .5 = B DISPLAY "WRITTEN EQ-B"
           ELSE DISPLAY "WRITTEN NE-B" END-IF
           IF A + .5 = A DISPLAY "WRITTEN EQ-A"
           ELSE DISPLAY "WRITTEN NE-A" END-IF
           MOVE FUNCTION ORD-MAX (
               .3333333333333333333333333333333
               1 / K) TO R
           MOVE R TO R-E
           DISPLAY "WRITTEN ORD-MAX " R-E
           IF 1 / K = .3333333333333333333333333333333
               DISPLAY "WRITTEN QUOTIENT EQUAL"
           ELSE
               DISPLAY "WRITTEN QUOTIENT UNEQUAL"
           END-IF
           GOBACK.
       END PROGRAM SGNASP.
       END PROGRAM SGNA.
