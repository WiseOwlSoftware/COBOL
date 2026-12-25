      *>--- conformance-case
      *> id: pb7902_define_within_replaced_text
      *> rules: [GR-7.3.11.4-1, GR-7.3.4-1, GR-7.2.3.4-9,
      *>    GR-7.2.4.4-8, 2014-GR-7.3.3-1, 2014-GR-7.2.2.3-10,
      *>    2014-GR-7.2.3.3-8, 2002-GR-7.1.3.3-8, 2002-SR-7.2.2-8,
      *>    2014-SR-7.3.2-8, SR-7.3.3-8, 2002-GR-7.2.9.3-1,
      *>    2014-GR-7.3.9.3-1]
      *> accept: {from: 2002}
      *> files: [PB7902D.cpy, PB7902P.cpy]
      *> source-format: fixed
      *>---
      *> kb/Work PB7902 - a DEFINE directive line inside the text a COPY
      *> or REPLACE statement replaces keeps its place: 7.3.4 1) "A
      *> compiler directive line is not affected by the replacing action
      *> of a COPY statement or a REPLACE statement", and 7.3.11.4 1)
      *> gives the name its value "In text that follows a DEFINE
      *> directive".
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   xyzuvw    VALUE "abc" matches across DEFINE K AS 7 in the
      *>             COPY statement's library text (a single space,
      *>             7.2.3.4 9) c) 5.), VALUE "def" across DEFINE K AS 3
      *>             in the text REPLACE governs.
      *>   7935      the values of C1 to C4, each the one of the DEFINE
      *>             it follows. C1 and C3 stand on the line the match
      *>             ends on, after its DEFINE: a C3 joined to the line
      *>             the replacement begins on reads the value before
      *>             that DEFINE, 9.
      *>   x-y-five  one match across DEFINE W and the IF that reads it.
      *>   after=5   W, set in library text, holds in the text after the
      *>             COPY statement.
       >>DEFINE K AS 1
       >>DEFINE W AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7902DEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY PB7902D REPLACING ==VALUE "abc"== BY ==VALUE "xyz"==.
       REPLACE ==VALUE "def"== BY ==VALUE "uvw"==.
       01 A2 PIC X(3) VALUE
       >>DEFINE K AS 3 OVERRIDE
           "def". 01 C3 CONSTANT FROM K.
       >>DEFINE K AS 5 OVERRIDE
       01 C4 CONSTANT FROM K.
       REPLACE OFF.
       01 T PIC X(3).
       01 R.
          05 O1 PIC 9 VALUE C1.
          05 O2 PIC 9 VALUE C2.
          05 O3 PIC 9 VALUE C3.
          05 O4 PIC 9 VALUE C4.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE A1 TO T.
           DISPLAY T A2.
           DISPLAY R.
           COPY PB7902P REPLACING =="x" "y" "five"==
               BY =="x-y-five"==.
       >>IF W = 5
           DISPLAY "after=5".
       >>ELSE
           DISPLAY "after=1".
       >>END-IF
           STOP RUN.
