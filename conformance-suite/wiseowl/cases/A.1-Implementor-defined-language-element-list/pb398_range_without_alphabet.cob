*>--- conformance-case
*> id: pb398_range_without_alphabet
*> rules: [DOC-A.1-203, 2014-DOC-A.1-185, GR-14.7.8-2, 2014-GR-14.7.7-2]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> "When there is no IN alphabet-name phrase specified for the range, the collating sequence is defined by the
      *> implementor" (§2023:14.7.8 GR2). WiseOwl COBOL's determination (docs/conformance, DOC-A.1-203) is the program
      *> collating sequence. AL puts Z first and A last.
      *>   C  "A" THRU "M" is inverted under AL, so the range is empty and C is outside it. The native sequence
      *>      would answer IN.
      *>   H  N"C" THRU N"A": no national program collating sequence is declared, so the native national one
      *>      applies, in which C follows A: empty, OUT.
      *>   N  ALL "X" THRU "A" under AL, on an occurs-depending group of two characters that holds "XX": the
      *>      figurative constant takes the group's current size (§2023:8.3.3.6.4 GR2), so the first end equals
      *>      the group: IN.
      *>   P  "M" THRU "C" under AL holds "F": IN. The native sequence would answer OUT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB398NOALPH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER PROGRAM COLLATING SEQUENCE AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC X VALUE "C".
       01 WS-F PIC X VALUE "F".
          88 F-RNG VALUE "M" THRU "C".
       01 WS-NB PIC N VALUE N"B".
       01 N PIC 9 VALUE 2.
       01 GV.
          88 GV-RNGX VALUE ALL "X" THRU "A".
          05 GE PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-C
               WHEN "A" THRU "M"   DISPLAY "C=IN"
               WHEN OTHER          DISPLAY "C=OUT"
           END-EVALUATE
           EVALUATE WS-NB
               WHEN N"C" THRU N"A" DISPLAY "H=IN"
               WHEN OTHER          DISPLAY "H=OUT"
           END-EVALUATE
           MOVE ALL "X" TO GV
           IF GV-RNGX DISPLAY "N=IN" ELSE DISPLAY "N=OUT" END-IF
           IF F-RNG   DISPLAY "P=IN" ELSE DISPLAY "P=OUT" END-IF
           STOP RUN.
