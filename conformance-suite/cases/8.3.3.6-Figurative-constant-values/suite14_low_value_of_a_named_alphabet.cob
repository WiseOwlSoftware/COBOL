      *>--- conformance-case
      *> id: suite14_low_value_of_a_named_alphabet
      *> rules: [GR-8.3.3.6.4-7, 2002-GR-8.3.1.2.5.3-6,
      *>    2014-GR-8.3.1.2.5.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.3.1.2.5.3 GR6: "At runtime, when referenced outside
      *> the SPECIAL-NAMES paragraph, the low-value format represents
      *> the character, or multiple-character combination, that has
      *> the lowest ordinal position in the runtime collating
      *> sequence."; "If the context of the figurative constant
      *> requires national characters, the national program collating
      *> sequence is used; otherwise, the alphanumeric program
      *> collating sequence is used."
      *> The alphanumeric sequence begins with C and the national one
      *> with F, so LOW-VALUE is "C" in an alphanumeric item and N"F"
      *> in a national one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LOWAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE
           FOR ALPHANUMERIC IS AL FOR NATIONAL IS NL.
       SPECIAL-NAMES.
           ALPHABET AL IS "C" "B" "A"
           ALPHABET NL FOR NATIONAL IS N"F" N"E" N"D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(2).
       01 N PIC N(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE LOW-VALUE TO X
           IF X = "CC" DISPLAY "ALPHANUMERIC C"
           ELSE DISPLAY "ALPHANUMERIC NOT C" END-IF
           MOVE LOW-VALUES TO N
           IF N = N"FF" DISPLAY "NATIONAL F"
           ELSE DISPLAY "NATIONAL NOT F" END-IF
           STOP RUN.
