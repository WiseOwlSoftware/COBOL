      *>--- conformance-case
      *> id: string_operands_all_national
      *> rules: [SR-14.9.43.3-1, 2002-SR-14.8.39.2-1,
      *>    2014-SR-14.9.39.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.39.2 SR1: "If any one of literal-1, literal-2,
      *> identifier-1, identifier-2, or identifier-3 is of class
      *> national, then all shall be of class national." The legal
      *> side: every one of the five is national, items of usage
      *> national and national literals.
      *>
      *> AB up to the delimiter, then CD: the receiving item is
      *> compared inside the program with N"ABCD**"; its two last
      *> positions, to which nothing is sent, keep what they held.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC N(4) VALUE N"AB/Z".
       01  D PIC N VALUE N"/".
       01  R PIC N(6) VALUE N"******".
       PROCEDURE DIVISION.
       MAIN-P.
           STRING A DELIMITED BY D
               N"CD/EF" DELIMITED BY N"/"
               INTO R.
           IF R = N"ABCD**"
               DISPLAY "NATIONAL OK"
           ELSE
               DISPLAY "NATIONAL WRONG".
           STOP RUN.
