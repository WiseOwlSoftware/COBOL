      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-content-classes
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-DATA-INCOMPATIBLE, by the class of the sending item. A
      *>   position of a boolean item that is not 0 or 1 is 0. In the
      *>   de-editing of a numeric-edited item a position that is not
      *>   a digit is 0, and a digit keeps its place. A character of
      *>   a DISPLAY number that is not a digit gives no digit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3 PIC X(3).
       01 B3 REDEFINES X3 PIC 1(3).
       01 N3 REDEFINES X3 PIC 9(3).
       01 X6 PIC X(6).
       01 E6 REDEFINES X6 PIC ZZ9.99.
       01 BR PIC 1(3).
       01 R PIC 9(3)V99.
       01 K PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "1x0" TO X3.
           MOVE B3 TO BR.
           DISPLAY "BOOLEAN " BR.
           MOVE "A1.2C " TO X6.
           MOVE E6 TO R.
           IF R = 10 DISPLAY "EDITED 10".
           MOVE "1A3" TO X3.
           MOVE N3 TO K.
           DISPLAY "NUMERIC " K.
           STOP RUN.
