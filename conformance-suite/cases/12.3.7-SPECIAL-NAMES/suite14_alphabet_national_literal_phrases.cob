      *>--- conformance-case
      *> id: suite14_alphabet_national_literal_phrases
      *> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14,
      *>    2002-SR-12.2.6.2-14, SR-12.3.7.3-11, 2014-SR-12.3.6.2-11,
      *>    2002-SR-12.2.6.2-11, 2002-GR-12.2.6.3-7, GR-12.3.7.4-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR14c.1: "Each numeric literal shall be an
      *> unsigned integer"
      *> §2014:12.3.6.2 SR14c.2: "Each noninteger literal shall be a
      *> national literal."
      *> A national alphabet of national literals, each one character
      *> long where ALSO or THRU is written: B and b share the first
      *> position, so they compare equal. The control of the cases that
      *> write a literal the rules refuse in the same clause.
      *> WPYHG3O: the numeric literals of N-ORD are ordinals within the
      *> range of the native national set, which has more than 68
      *> characters. The first and the third character of N-ORD are then
      *> the 66th and the 68th of the native set (§2014:12.3.6.3 GR7).
      *> Fails if a compiler refuses numeric literals in a national
      *> alphabet, or takes them for the digits.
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
           CALL "WPYHG3O"
           STOP RUN.
       END PROGRAM WPYHG3V.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WPYHG3O.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET N-ORD FOR NATIONAL IS 66 THRU 68
           SYMBOLIC CHARACTERS FOR NATIONAL S1 S2 ARE 66 68
           SYMBOLIC CHARACTERS FOR NATIONAL S3 S4 ARE 1 3 IN N-ORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C1 PIC N.
       01 C2 PIC N.
       01 C3 PIC N.
       01 C4 PIC N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE S1 TO C1
           MOVE S2 TO C2
           MOVE S3 TO C3
           MOVE S4 TO C4
           IF C1 = C3 AND C2 = C4 AND C1 NOT = C2
               DISPLAY "ORDINALS: THE SAME CHARACTERS"
           ELSE
               DISPLAY "ORDINALS: OTHER CHARACTERS"
           END-IF
           GOBACK.
       END PROGRAM WPYHG3O.
