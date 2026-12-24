      *>--- conformance-case
      *> id: concatenation_classes_and_longest_value
      *> rules: [2002-SR-8.8.3.2-1, 2002-SR-8.8.3.2-2,
      *>    2002-GR-8.8.3.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.3.2 SR1: the operands are of one class,
      *> alphanumeric, boolean or national, and a figurative
      *> constant may stand for either or for both. SR2: the result
      *> may have 160 characters. §2002:8.8.3.3 GR2: the value is
      *> the concatenation of the operands' values.
      *> Four literals of 40 characters, A to D, make a value of
      *> 160: its length is 160 and the letters change after 40, 80
      *> and 120.
      *> X & SPACE & Y is X, a space, Y. ZERO & ZERO, both
      *> figurative constants, is the two characters 00 (GR1b).
      *> B"10" & ZERO & B"1" is 1001; N"A" & SPACE & N"B" is A, a
      *> space, B.
      *> Fails if a class or a figurative constant is refused, if
      *> the longest value is refused or cut, or if an operand is
      *> dropped.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONCLNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(160).
       01  L PIC 9(3).
       01  B PIC 1(4).
       01  B-X PIC X(4).
       01  N PIC N(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
              & "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB"
              & "CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC"
              & "DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD"
              TO W
           IF W(40:2) = "AB" AND W(80:2) = "BC"
              AND W(120:2) = "CD" AND W(160:1) = "D"
               DISPLAY "160 CHARACTERS IN ORDER"
           ELSE
               DISPLAY "WRONG: 160 CHARACTERS IN ORDER"
           END-IF
           MOVE FUNCTION LENGTH
              ("AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
              & "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB"
              & "CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC"
              & "DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD") TO L
           IF L = 160
               DISPLAY "LENGTH 160"
           ELSE
               DISPLAY "WRONG: LENGTH 160"
           END-IF
           MOVE "X" & SPACE & "Y" TO W
           IF W = "X Y"
               DISPLAY "X Y"
           ELSE
               DISPLAY "WRONG: X Y"
           END-IF
           MOVE ZERO & ZERO TO W
           IF W = "00"
               DISPLAY "00"
           ELSE
               DISPLAY "WRONG: 00"
           END-IF
           MOVE B"10" & ZERO & B"1" TO B
           MOVE B TO B-X
           DISPLAY B-X
           MOVE N"A" & SPACE & N"B" TO N
           IF N = N"A B"
               DISPLAY "NATIONAL A B"
           ELSE
               DISPLAY "WRONG: NATIONAL A B"
           END-IF
           STOP RUN.
