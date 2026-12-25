      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-10
      *> rules: [2014-SR-13.18.40.2-10, SR-13.18.40.3-13,
      *>    2002-SR-13.16.38.2-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_40_2-10-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR13: with DECIMAL-POINT IS COMMA "The rules
      *> for the symbol period apply to the symbol comma"
      *> (§2014:13.18.40.2 SR10 and §2002:13.16.38.2 SR11 the same). One
      *> of them: the symbol '.' may appear only once in
      *> character-string-1. The marked character-string has the comma,
      *> here the decimal separator, twice. A compiler that still counts
      *> the periods takes it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3506.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC 9,9,9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12,3 TO A.
           DISPLAY "[" A "]".
           STOP RUN.
