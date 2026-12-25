      *>--- conformance-case
      *> id: g85_bf03_08
      *> rules: [1989-FMT-A.2.31.2, 1989-RV-A.2.31.4-1,
      *>    2002-RV-15.5-T22.52, 1989-AR-A.2.31.3-1]
      *> accept: [85, 2002, 2014]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.31.2 - the format FUNCTION ORD ( argument-1 ), with a
      *> literal, an alphanumeric and an alphabetic argument
      *> (§1989:A.2.31.3 AR1). §1989:A.2.31.4 RV1 - the returned value
      *> is the ordinal position of argument-1 in the collating sequence
      *> for the program. AL puts "C" "B" "A" at positions 1 2 3, which
      *> the program fixes; where the other native characters fall is
      *> the implementor's (§1985:VI.4.5.4 GR4 places them in native
      *> order after these), so no character outside AL is asked. An ORD
      *> that used the native order prints other positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0308.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "C" "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XB PIC X VALUE "B".
       01  AA PIC A VALUE "A".
       01  N5 PIC 9(5).
       01  N5-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE N5 = FUNCTION ORD ( "C" ).
           MOVE N5 TO N5-E
           DISPLAY "ORD-C=" N5-E.
           COMPUTE N5 = FUNCTION ORD(XB).
           MOVE N5 TO N5-E
           DISPLAY "ORD-B=" N5-E.
           COMPUTE N5 = FUNCTION ORD(AA).
           MOVE N5 TO N5-E
           DISPLAY "ORD-A=" N5-E.
           STOP RUN.
