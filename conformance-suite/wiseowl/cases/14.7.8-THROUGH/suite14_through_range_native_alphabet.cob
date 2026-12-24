      *>--- conformance-case
      *> id: suite14_through_range_native_alphabet
      *> rules: [GR-14.7.8-2, 2014-GR-14.7.7-2, 2002-GR-14.6.7-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.7.7 GR2: "When the alphabet-name is associated with
      *> the native collating sequence, the computer's runtime collating
      *> sequence is used at the time the values are used in execution."
      *> The program collating sequence puts F before E before D before
      *> C, so the range C THRU E is inverted in it and E THRU C, IN
      *> that alphabet, holds D. IN NAT names an
      *> alphabet that is the native collating sequence. WiseOwl COBOL's
      *> is the order of the code points, in which C, D and E ascend,
      *> so the range holds D there. No portable program can know it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WP2CLNE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "F" "E" "D" "C" "B"
           ALPHABET NAT IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC X VALUE "D".
          88 PROGRAM-RANGE VALUE "E" THRU "C" IN REV.
          88 NATIVE-RANGE VALUE "C" THRU "E" IN NAT.
       PROCEDURE DIVISION.
       MAIN-P.
           IF PROGRAM-RANGE DISPLAY "PROGRAM" END-IF
           IF NATIVE-RANGE DISPLAY "NATIVE" END-IF
           EVALUATE C
               WHEN "C" THRU "E" IN NAT DISPLAY "IN"
               WHEN OTHER DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
