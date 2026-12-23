*>--- conformance-case
*> id: pb1_intrinsic_formats
*> rules: [AR-15.75.3-5, FMT-15.71.2, FMT-15.72.2, FMT-15.74.2,
*>    2014-AR-15.70.2-5, 2014-FMT-15.66.1, 2014-FMT-15.67.1,
*>    2014-FMT-15.69.1]
*> accept: {from: 2002}
*> requires: [A.3-22]
*> source-format: free
*>---
      *> The general formats of ORD-MAX, ORD-MIN and PRESENT-VALUE, plus RANDOM's sequence rules. Every
      *> value below is derived from the spec (2002 numbering; the 2023 rows are in the rules list):
      *>   §2002:15.58.1 FUNCTION ORD-MAX ( {argument-1} … )  variadic; §2002:15.58.3 RV3 leftmost wins on a tie
      *>   §2002:15.59.1 FUNCTION ORD-MIN ( {argument-1} … )  variadic
      *>   §2002:15.61.1 FUNCTION PRESENT-VALUE ( argument-1 {argument-2} … )
      *>   §2002:15.61.3 RV1: for one occurrence, argument-2 / (1 + argument-1); for two, that plus
      *>               argument-2b / (1 + argument-1)**2.  With rate 1.0: 100/2 = 50; 100/2 + 100/4 = 75.
      *>   §2002:15.62.2 AR5 + §2002:15.62.3 RV2: a reference WITHOUT argument-1 returns the NEXT number in
      *>               the current sequence, and a given seed always yields the same sequence. Both are
      *>               asserted STRUCTURALLY (differs / reproduces), never as an implementation's own numbers.
      *> The PRESENT-VALUE result is moved to the unsigned numeric-edited RE before DISPLAY, so the printed
      *> form is fixed by RE's picture and not by the implementor's DISPLAY conversion of a scaled item
      *> (§2002:14.8.10.3 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1FORMATS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R    PIC 9(6)V99 VALUE 0.
       01 RE   PIC 9(6).99.
       01 N    PIC 9(3).
       01 A    USAGE FLOAT-LONG.
       01 B    USAGE FLOAT-LONG.
       01 C    USAGE FLOAT-LONG.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION ORD-MAX(3 9 1)
           MOVE N TO N-E
           DISPLAY N-E
           COMPUTE N = FUNCTION ORD-MIN(3 9 1)
           MOVE N TO N-E
           DISPLAY N-E
           COMPUTE N = FUNCTION ORD-MAX(7 7 2)
           MOVE N TO N-E
           DISPLAY N-E
           COMPUTE R = FUNCTION PRESENT-VALUE(1.0 100)
           MOVE R TO RE
           DISPLAY RE
           COMPUTE R = FUNCTION PRESENT-VALUE(1.0 100 100)
           MOVE R TO RE
           DISPLAY RE
           COMPUTE A = FUNCTION RANDOM(7)
           COMPUTE B = FUNCTION RANDOM
           COMPUTE C = FUNCTION RANDOM
           IF B NOT = C DISPLAY "SEQ-ADVANCES" ELSE DISPLAY "SEQ-STUCK" END-IF
           COMPUTE A = FUNCTION RANDOM(7)
           COMPUTE C = FUNCTION RANDOM
           IF B = C DISPLAY "SEED-REPRODUCES" ELSE DISPLAY "SEED-VARIES" END-IF
           STOP RUN.
