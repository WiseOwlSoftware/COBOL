      *>--- conformance-case
      *> id: 2002-SR-C-p1
      *> rules: [2002-SR-C-p1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:C p1: "This annex presents the repertoire of characters
      *> permitted in user-defined words" A user-defined word of basic
      *> letters, a digit, a hyphen and an underscore is accepted and
      *> names its item. A compiler that refuses one of these
      *> characters in a word fails. The characters of the other
      *> scripts are in the tests of C.2.1.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ANNEXC.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 CAFE_NAME-9  PIC X(5) VALUE "ALPHA".
000600 PROCEDURE DIVISION.
000700     DISPLAY CAFE_NAME-9
000800     STOP RUN.
