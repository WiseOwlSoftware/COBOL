*>--- conformance-case
*> id: pb136_subscript_expressions
*> rules: [GR-8.4.2.3.4-1, GR-8.8.1.2-5, FMT-8.4.2.3.2,
*>    2014-GR-8.4.1.2.3-1, 2002-SR-8.8.1.1-5, 2014-SR-8.8.1.1-5,
*>    2002-GR-8.4.1.2.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> kb/Work PB136 - the subscript splitter and quotient evaluation. (1) The spec's own NOTE 2 form:
      *> a depth-0 '(' after an identifier starts a NEW subscript segment when the name carries no OCCURS
      *> (XCOUNTER), so `DOG (XCOUNTER (- YCOUNTER + 3))` is subscripts [3, 2] -> 77 (it was rejected
      *> with a wrong-subscript-count error); after a TABLE name the '(' is the name's own subscript, so
      *> `DOG (BAKER (I) 3)` stays [BAKER(I), 3] -> 66 (declaration-informed splitting - the ambiguity
      *> 8.4.2.3.2 leaves to the declarations). (2) A quotient-bearing subscript is evaluated exactly
      *> (8.4.2.3.4 GR1b): (3+4-1)/2 = 3 -> 88. A non-integer quotient such as (3+4)/2 sets the fatal
      *> EC-BOUND-SUBSCRIPT, and with checking off what follows is implementor-defined (14.6.13.1.3 GR8),
      *> so this leg uses an integral quotient.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          02 R1 OCCURS 4.
             03 DOG PIC 9(2) OCCURS 4.
       01 G2.
          02 BAKER PIC 9 OCCURS 5.
       01 XCOUNTER PIC 9 VALUE 3.
       01 YCOUNTER PIC 9 VALUE 1.
       01 W-A PIC 9(4) VALUE 3.
       01 W-B PIC 9(4) VALUE 4.
       01 E1.
          02 E PIC 9(2) OCCURS 9.
       01 I PIC 9 VALUE 2.
01  DOG-E1 PIC Z9.
01  DOG-E2 PIC Z9.
01  E-E1 PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 77 TO DOG(3, 2)
           MOVE DOG (XCOUNTER (- YCOUNTER + 3)) TO DOG-E1
           DISPLAY "N2=" DOG-E1
           MOVE 2 TO BAKER(2)
           MOVE 66 TO DOG(2, 3)
           MOVE DOG (BAKER (I) 3) TO DOG-E2
           DISPLAY "TS=" DOG-E2
           MOVE 88 TO E(3)
           MOVE E ((W-A + W-B - 1) / 2) TO E-E1
           DISPLAY "Q-EXACT=" E-E1
           STOP RUN.
