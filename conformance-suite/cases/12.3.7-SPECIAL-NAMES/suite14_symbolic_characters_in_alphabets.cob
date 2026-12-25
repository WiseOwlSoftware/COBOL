      *>--- conformance-case
      *> id: suite14_symbolic_characters_in_alphabets
      *> rules: [SR-12.3.7.3-16, 2014-SR-12.3.6.2-16,
      *>    2002-SR-12.2.6.2-16, GR-12.3.7.4-7, 2014-GR-12.3.6.3-7,
      *>    2002-GR-12.2.6.3-7, 2014-FMT-12.3.6.1, 2002-FMT-12.2.6.1,
      *>    2002-GR-12.2.6.3-11, 2014-GR-12.3.6.3-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR16b: "The relationship between each
      *> symbolic-character-1 and the corresponding integer-1 is by
      *> position in the SYMBOLIC CHARACTERS clause."
      *> §2014:12.3.6.2 SR16f1: "alphabet-name-3 shall reference an
      *> alphabet that defines a national character set"
      *> Each symbolic character is paired by position with its integer.
      *> In AL, whose first position M and N share, positions 2, 3 and 4
      *> are K, L and J; in NL, positions 1 and 2 are P and Q. A
      *> compiler that pairs in another order, that counts M and N as
      *> two positions, or that takes the ordinal in the native set has
      *> other characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1HSIWGK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "M" ALSO "N" "K" "L" "J"
           ALPHABET NL FOR NATIONAL IS N"P" N"Q"
           SYMBOLIC CHARACTERS S1 S2 ARE 4 2 IN AL
           SYMBOLIC CHARACTERS FOR ALPHANUMERIC
           S3 IS 3 S4 IS 2 IN AL
           SYMBOLIC CHARACTERS FOR NATIONAL
           N1 N2 ARE 2 1 IN NL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4).
       01 NA PIC N.
       01 NB PIC N.
       PROCEDURE DIVISION.
       MAIN-P.
           STRING S1 S2 S3 S4 DELIMITED BY SIZE INTO X
           IF X = "JKLK" DISPLAY "ALPHANUMERIC IN ORDER"
           ELSE DISPLAY "ALPHANUMERIC WRONG" END-IF
           MOVE N1 TO NA
           MOVE N2 TO NB
           IF NA = N"Q" AND NB = N"P" DISPLAY "NATIONAL IN ORDER"
           ELSE DISPLAY "NATIONAL WRONG" END-IF
           STOP RUN.
