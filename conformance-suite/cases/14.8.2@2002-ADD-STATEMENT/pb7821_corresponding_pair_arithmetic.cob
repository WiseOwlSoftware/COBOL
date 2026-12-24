      *>--- conformance-case
      *> id: pb7821_corresponding_pair_arithmetic
      *> rules: [2002-GR-14.8.2.3-5, 2014-GR-14.9.2.3-5]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-5, 2014-A.3-16, 2014-A.4.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7821.  With the CORRESPONDING phrase "the results
      *> are the same as if the user had referred to each pair of
      *> corresponding identifiers in separate ADD statements"
      *> (2002 14.8.2.3 GR5, 14.8.40.3 GR5 for SUBTRACT).  Under
      *> ARITHMETIC IS STANDARD an operation with a float-long operand
      *> uses native arithmetic (2002 8.8.1.3), so a pair that has one
      *> does too, and the pair beside it without one stays standard.
      *> Every group is worked on with CORRESPONDING, its twin with
      *> the separate statements, and the two are compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7821A.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S.
          05 F USAGE FLOAT-LONG VALUE 0.1.
          05 G USAGE FLOAT-LONG VALUE 1.0E16.
          05 D PIC 9(5)V9(3) VALUE 1.125.
       01 A.
          05 F USAGE FLOAT-LONG VALUE 0.2.
          05 G PIC 9(17)V9(3) VALUE 1.
          05 D PIC S9(5)V99 VALUE 2.
       01 B.
          05 F USAGE FLOAT-LONG VALUE 0.2.
          05 G PIC 9(17)V9(3) VALUE 1.
          05 D PIC S9(5)V99 VALUE 2.
       01 ED PIC -(4)9.99.
       PROCEDURE DIVISION.
       P0.
           ADD CORRESPONDING S TO A ROUNDED
           ADD F OF S TO F OF B ROUNDED
           ADD G OF S TO G OF B ROUNDED
           ADD D OF S TO D OF B ROUNDED
           DISPLAY "ADD"
           PERFORM COMPARE-PAIRS
           SUBTRACT CORRESPONDING S FROM A
           SUBTRACT F OF S FROM F OF B
           SUBTRACT G OF S FROM G OF B
           SUBTRACT D OF S FROM D OF B
           DISPLAY "SUBTRACT"
           PERFORM COMPARE-PAIRS
           STOP RUN.
       COMPARE-PAIRS.
           IF F OF A = F OF B DISPLAY "F SAME"
               ELSE DISPLAY "F " F OF A " NOT " F OF B END-IF
           IF G OF A = G OF B DISPLAY "G SAME"
               ELSE DISPLAY "G " G OF A " NOT " G OF B END-IF
           IF D OF A = D OF B DISPLAY "D SAME"
               ELSE DISPLAY "D " D OF A " NOT " D OF B END-IF
           MOVE D OF A TO ED
           DISPLAY ED.
