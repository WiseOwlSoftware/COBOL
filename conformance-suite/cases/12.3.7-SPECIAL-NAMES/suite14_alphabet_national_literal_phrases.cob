      *>--- conformance-case
      *> id: suite14_alphabet_national_literal_phrases
      *> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14,
      *>    2002-SR-12.2.6.2-14, SR-12.3.7.3-11, 2014-SR-12.3.6.2-11,
      *>    2002-SR-12.2.6.2-11, 2002-GR-12.2.6.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR14c1: "Each numeric literal shall be an
      *> unsigned integer"
      *> §2014:12.3.6.2 SR14c2: "Each noninteger literal shall be a
      *> national literal."
      *> A national alphabet of national literals, each one character
      *> long where ALSO or THRU is written: B and b share the first
      *> position, so they compare equal. The control of the cases that
      *> write a literal the rules refuse in the same clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WPYHG3V.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NA.
       SPECIAL-NAMES.
           ALPHABET NA FOR NATIONAL IS
               N"B" ALSO N"b" N"A" N"X" THRU N"Z".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N VALUE N"B".
       01 N2 PIC N VALUE N"b".
       PROCEDURE DIVISION.
       MAIN-P.
           IF N1 = N2 DISPLAY "B AND b EQUAL"
           ELSE DISPLAY "B AND b UNEQUAL" END-IF
           STOP RUN.
