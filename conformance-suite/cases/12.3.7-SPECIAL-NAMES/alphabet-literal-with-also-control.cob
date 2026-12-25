      *>--- conformance-case
      *> id: alphabet-literal-with-also-control
      *> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14,
      *>    2002-SR-12.2.6.2-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of alphabet-character-twice-in-one-literal and
      *> of alphabet-two-characters-before-also: a literal of three
      *> different characters, and literals of one character with
      *> ALSO. A and C have the same position in the sequence, so
      *> they are equal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108TC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "XYZ" "A" ALSO "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = "C" DISPLAY "EQUAL" ELSE DISPLAY "UNEQUAL" END-IF
           STOP RUN.
