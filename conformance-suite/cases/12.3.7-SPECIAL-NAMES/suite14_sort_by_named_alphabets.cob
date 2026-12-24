      *>--- conformance-case
      *> id: suite14_sort_by_named_alphabets
      *> rules: [GR-12.3.7.4-7, 2014-GR-12.3.6.3-7, 2002-GR-12.2.6.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.3 GR7: "The ALPHABET clause provides a means of
      *> relating a name to a specified coded character set or collating
      *> sequence, or both."
      *> Table 7 gives STANDARD-1 and STANDARD-2 a collating sequence.
      *> ISO/IEC 646 places the digits before the capital letters and
      *> those before the small letters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WJ0EOH0.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET S1 IS STANDARD-1
           ALPHABET S2 IS STANDARD-2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 4.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "aA9b" TO T
           SORT E ASCENDING E COLLATING SEQUENCE IS S1
           DISPLAY "STANDARD-1 " T
           MOVE "aA9b" TO T
           SORT E ASCENDING E COLLATING SEQUENCE IS S2
           DISPLAY "STANDARD-2 " T
           STOP RUN.
