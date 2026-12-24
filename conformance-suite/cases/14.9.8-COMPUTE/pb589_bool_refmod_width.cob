*>--- conformance-case
*> id: pb589_bool_refmod_width
*> rules: [GR-14.9.8.4-3, 2002-GR-14.8.7.3-3, 2014-GR-14.9.7.3-3]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> kb/Work PB589 - a boolean operand whose LENGTH is a run-time
      *> quantity. The value of a boolean expression has the length of
      *> the larger operand (8.8.2 GR10; 14.9.8.4 GR3: "the largest
      *> boolean item referenced in the expression"). A
      *> reference-modified operand is the unique data item of the SLICE
      *> (8.4.3.3.4 GR5), and a function-identifier references a
      *> temporary data item (8.4.3.2.4 GR1) - BOOLEAN-OF-INTEGER's is
      *> argument-2 positions (15.13). In each line the other operand is
      *> no longer than the item whose length is shown, and B-NOT turns
      *> the zeros of that length to ones: a longer value would show
      *> more ones. The receiver R8 zero-fills on the right (14.6.8.6).
      *> L1 - B8(1:3), a literal length: 000 or 01(0) = 010, B-NOT 101
      *>      -> 10100000. With the 8 positions of B8: 10111111.
      *> L2 - B8(1:N), N = 3: the same slice, length a data-name.
      *> L3 - B8(K:), K = 6: the to-the-end slice is positions 6-8 = 3.
      *> L4 - B8(1:M), M = 1, B2 and a literal of 1 position: the
      *>      largest is B2 (2): 0(0) or 00 or 1(0) = 10, B-NOT 01
      *>      -> 01000000.
      *> L5 - BOOLEAN-OF-INTEGER(2, W), W = 2, is B"10": or 0(0) = 10,
      *>      B-NOT 01 -> 01000000.
      *> L6 - the literal-argument control of L5 -> 01000000.
      *> S1 - 8.8.4.3.3 SR1 ("shall reference only boolean items of
      *>      length 1") cannot be decided at compile time for BX(1:M) or
      *>      BX(2:M); M = 1 makes both conforming, so they compile and
      *>      evaluate to BX's positions 1 (1) and 2 (0). Before the fix
      *>      they were REJECTED as 8-position operands (COBOL1511).
      *> E1 - 14.9.13.3 SR6 a): the same slice facing TRUE is a
      *>      one-boolean-character condition -> WHEN taken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB589RMW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B8 PIC 1(8) USAGE BIT VALUE B"00000000".
       01 B2 PIC 1(2) USAGE BIT VALUE B"00".
       01 BX PIC 1(8) USAGE BIT VALUE B"10000000".
       01 R8 PIC 1(8) USAGE BIT.
       01 N  PIC 9 VALUE 3.
       01 K  PIC 9 VALUE 6.
       01 M  PIC 9 VALUE 1.
       01 W  PIC 9 VALUE 2.
       01  R8-E PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R8 = B-NOT (B8(1:3) B-OR B"01")
           MOVE R8 TO R8-E
           DISPLAY "L1=[" R8-E "]"
           COMPUTE R8 = B-NOT (B8(1:N) B-OR B"01")
           MOVE R8 TO R8-E
           DISPLAY "L2=[" R8-E "]"
           COMPUTE R8 = B-NOT (B8(K:) B-OR B"01")
           MOVE R8 TO R8-E
           DISPLAY "L3=[" R8-E "]"
           COMPUTE R8 = B-NOT (B8(1:M) B-OR B2 B-OR B"1")
           MOVE R8 TO R8-E
           DISPLAY "L4=[" R8-E "]"
           COMPUTE R8 = B-NOT (FUNCTION BOOLEAN-OF-INTEGER(2, W)
                               B-OR B"0")
           MOVE R8 TO R8-E
           DISPLAY "L5=[" R8-E "]"
           COMPUTE R8 = B-NOT (FUNCTION BOOLEAN-OF-INTEGER(2, 2)
                               B-OR B"0")
           MOVE R8 TO R8-E
           DISPLAY "L6=[" R8-E "]"
           IF BX(1:M)
              DISPLAY "S1A=TRUE"
           ELSE
              DISPLAY "S1A=FALSE"
           END-IF
           IF BX(2:M)
              DISPLAY "S1B=TRUE"
           ELSE
              DISPLAY "S1B=FALSE"
           END-IF
           EVALUATE TRUE
              WHEN BX(1:M)
                 DISPLAY "E1=WHEN"
              WHEN OTHER
                 DISPLAY "E1=OTHER"
           END-EVALUATE
           STOP RUN.
