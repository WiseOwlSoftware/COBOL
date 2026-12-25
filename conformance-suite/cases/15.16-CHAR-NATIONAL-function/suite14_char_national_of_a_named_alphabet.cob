      *>--- conformance-case
      *> id: suite14_char_national_of_a_named_alphabet
      *> rules: [RV-15.16.1-p1, 2002-RV-15.14-p1, 2014-RV-15.15-p1,
      *>    2002-AR-15.14.2-2, AR-15.16.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:15.15 p1: "The CHAR-NATIONAL (national character)
      *> function returns a one-character value that is a character in
      *> the national program collating sequence having the ordinal
      *> position equal to the value of the argument."
      *> The national program collating sequence begins F, E, D, so
      *> its positions 1, 2 and 3 hold those characters. Each value
      *> fills one position of an item of three, the rest is space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CHNAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NL.
       SPECIAL-NAMES.
           ALPHABET NL FOR NATIONAL IS N"F" N"E" N"D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N3 PIC N(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION CHAR-NATIONAL (1) TO N3
           IF N3 = N"F  " DISPLAY "1 IS F"
           ELSE DISPLAY "1 IS NOT F" END-IF
           MOVE FUNCTION CHAR-NATIONAL (2) TO N3
           IF N3 = N"E  " DISPLAY "2 IS E"
           ELSE DISPLAY "2 IS NOT E" END-IF
           MOVE FUNCTION CHAR-NATIONAL (3) TO N3
           IF N3 = N"D  " DISPLAY "3 IS D"
           ELSE DISPLAY "3 IS NOT D" END-IF
           STOP RUN.
