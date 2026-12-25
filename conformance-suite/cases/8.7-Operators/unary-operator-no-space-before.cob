      *>--- conformance-case
      *> id: unary-operator-no-space-before
      *> rules: [SR-8.7.1-p1, 2014-SR-8.7.1-p1, 2002-SR-8.7.1-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: power_and_unary_operator_with_their_spaces
      *> source-format: fixed
      *>---
      *> §2023:8.7.1, §2014:8.7.1, §2002:8.7.1: the arithmetic
      *> operators "shall be preceded by a space and followed by a
      *> space except that no space is required between a left
      *> parenthesis and a unary operator or between a unary operator
      *> and a left parenthesis."
      *> On the marked line the unary operator + follows the word IF
      *> without a space; a space follows it. A plus sign is no
      *> character of a COBOL word, so the word IF ends before it.
      *> Fails if the space before an operator is asked for at the
      *> binary operators only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPSPC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 2.
       01  B PIC 9 VALUE 3.
       01  C PIC 99.
       01  E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE C = A ** B
           MOVE C TO E
           DISPLAY E
<<         IF+ A = 2 DISPLAY "TWO" ELSE DISPLAY "OTHER" END-IF
           STOP RUN.
