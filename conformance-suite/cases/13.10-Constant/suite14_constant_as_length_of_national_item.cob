      *>--- conformance-case
      *> id: suite14_constant_as_length_of_national_item
      *> rules: [GR-13.10.4-6, 2014-GR-13.10.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.10.4 GR6 (§2014:13.10.3 GR6): the value of a
      *> constant of the LENGTH phrase "is determined as specified
      *> in the LENGTH intrinsic function with the exception that
      *> when data-name-2 is an occurs-depending group item, the
      *> maximum size of the data item is used." W has three
      *> national characters, so K1 is 3, where a count of bytes is
      *> more. G has the current length 3 and the maximum length 6,
      *> so K2 is 6, where the LENGTH function gives 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CLN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC N(3).
       01  G.
           05  N PIC 9 VALUE 2.
           05  T PIC X OCCURS 1 TO 5 DEPENDING ON N.
       01  K1 CONSTANT AS LENGTH OF W.
       01  K2 CONSTANT AS LENGTH OF G.
       01  E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE K1 TO E
           DISPLAY "K1" E
           MOVE K2 TO E
           DISPLAY "K2" E
           STOP RUN.
