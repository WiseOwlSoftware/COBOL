      *>--- conformance-case
      *> id: suite14_through_range_ends_and_alphabet
      *> rules: [GR-14.7.8-2, 2014-GR-14.7.7-2, 2002-GR-14.6.7-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.7.7 GR2: "The range of values includes all values
      *> collating at the starting value and all successive ascending
      *> values in the applicable collating sequence up to and including
      *> all values collating at the ending value."
      *> §2014:14.7.7 GR2: "When the IN alphabet-name phrase is
      *> specified, the collating sequence used for range evaluation is
      *> the collating sequence defined by that alphabet."
      *> The program collating sequence puts F before E before D before
      *> C before B, the alphabet FWD the other way. Without IN the
      *> range E THRU C is evaluated in the program sequence, with IN
      *> FWD the range C THRU E in that alphabet. Each holds its two
      *> ends C and E and the value D between them, and neither B nor F.
      *> A compiler that ignores a sequence finds one of the ranges
      *> inverted and empty; one that excludes an end loses C or E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1UXVCLO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "F" "E" "D" "C" "B"
           ALPHABET FWD IS "B" "C" "D" "E" "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC X VALUE "B".
          88 REV-RANGE VALUE "E" THRU "C".
          88 FWD-RANGE VALUE "C" THRU "E" IN FWD.
       01 R PIC X.
       01 F PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "B" TO C
           PERFORM SHOW
           MOVE "C" TO C
           PERFORM SHOW
           MOVE "D" TO C
           PERFORM SHOW
           MOVE "E" TO C
           PERFORM SHOW
           MOVE "F" TO C
           PERFORM SHOW
           STOP RUN.
       SHOW.
           MOVE "-" TO R F
           IF REV-RANGE MOVE "R" TO R END-IF
           IF FWD-RANGE MOVE "F" TO F END-IF
           DISPLAY C R F
           EVALUATE C
               WHEN "E" THRU "C" DISPLAY "IN"
           END-EVALUATE
           EVALUATE C
               WHEN "C" THRU "E" IN FWD DISPLAY "IN"
           END-EVALUATE
           CONTINUE.
