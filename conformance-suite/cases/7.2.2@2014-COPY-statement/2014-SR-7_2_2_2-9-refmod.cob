      *>--- conformance-case
      *> id: 2014-SR-7_2_2_2-9-refmod
      *> rules: [2014-SR-7.2.2.2-9]
      *> files: [S7229R.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.2.2 SR9. A refusal: the identifier specified in
      *> the reference modifier of text-1 is a function-identifier
      *> of a user-defined function (a subscript and an argument
      *> have their own cases). Conforming control:
      *> pb7781_copy_replacing_identifier_formats, whose reference
      *> modifier holds FUNCTION LENGTH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7229R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5) VALUE "abcde".
       01 G VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 1.
       01 J PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY S7229R REPLACING
               S (FUNCTION MYUF (1): 1)
               BY S (1: 1).
           STOP RUN.
