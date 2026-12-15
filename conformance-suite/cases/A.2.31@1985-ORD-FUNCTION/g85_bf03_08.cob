      *>--- conformance-case
      *> id: g85_bf03_08
      *> rules: [1989-FMT-A.2.31.2, 1989-RV-A.2.31.4-1]
      *> accept: [85, 2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD returns "the
      *> ordinal position of argument-1 in the collating sequence for
      *> the program" (§1989:A.2.31.4 RV1). No portable program
      *> observes the expected lines, so the test stays out of the
      *> portable suite and WiseOwl alone runs it.
      *> §1989:A.2.31.2 - the format FUNCTION ORD ( argument-1 ), with a
      *> literal, an alphanumeric and an alphabetic argument
      *> (§1989:A.2.31.3 AR1). §1989:A.2.31.4 RV1 - the returned value
      *> is the ordinal position of argument-1 in the collating sequence
      *> for the program. AL puts "C" "B" "A" at positions 1 2 3; the
      *> other native characters follow in native order (§1985:VI.4.5.4
      *> GR4), so "D" is position 3 + 65 + 1 = 69 (65 native
      *> characters precede "A"). An ORD that used the native order
      *> prints 68 67 66 69 instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0308.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "C" "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XB PIC X VALUE "B".
       01  AA PIC A VALUE "A".
       01  XD PIC X VALUE "D".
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
           COMPUTE N5 = FUNCTION ORD(XD).
           MOVE N5 TO N5-E
           DISPLAY "ORD-D=" N5-E.
           STOP RUN.
