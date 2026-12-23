      *>--- conformance-case
      *> id: pb8168_relational_operator_without_spaces
      *> rules: [GR-8.3.1-p2, 2002-GR-8.3.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8168, the determination D-RELATIONAL-OPERATOR-SPACING
      *> (docs/conformance/3): from COBOL-2002 a relational operator
      *> written as characters, and the '=' of COMPUTE, need no space
      *> beside them. 2002, 2014 and 2023 8.7.5 state no space, where
      *> 1985 VI.6.3.1.1 did ("A space must precede and follow each
      *> reserved word comprising the relational operator"), and 8.7.1,
      *> 8.7.3 and 8.7.4 state one for the arithmetic, concatenation and
      *> invocation operators. At COBOL-85 it is refused:
      *> pb5989-relop-char-unspaced-refused-85.
      *> A = 1 and B = 2; each line prints when its condition is true,
      *> and A-B is still one word (8.3.1), 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8168RO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A    PIC S9(3) VALUE 1.
       01  B    PIC S9(3) VALUE 2.
       01  A-B  PIC S9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A<B DISPLAY "LESS" ELSE DISPLAY "WRONG".
           IF B>A DISPLAY "GREATER" ELSE DISPLAY "WRONG".
           IF A= 1 DISPLAY "EQUAL" ELSE DISPLAY "WRONG".
           IF A =B DISPLAY "WRONG" ELSE DISPLAY "UNEQUAL".
           IF A NOT=B DISPLAY "NOT EQUAL" ELSE DISPLAY "WRONG".
           IF (A)<=(B) DISPLAY "LESS OR EQUAL" ELSE DISPLAY "WRONG".
           IF B>=A DISPLAY "GREATER OR EQUAL" ELSE DISPLAY "WRONG".
           IF A>-1 DISPLAY "ABOVE -1" ELSE DISPLAY "WRONG".
           IF A-B=7 DISPLAY "ONE WORD" ELSE DISPLAY "WRONG".
           COMPUTE A=B.
           IF A=2 DISPLAY "ASSIGNED" ELSE DISPLAY "WRONG".
           STOP RUN.
