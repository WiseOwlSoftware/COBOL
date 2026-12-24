      *>--- conformance-case
      *> id: pb2017-binary-operator-no-space-after
      *> rules: [SR-8.7.1-p1, 2014-SR-8.7.1-p1, 2002-SR-8.7.1-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: arithmetic_operators_with_spaces_control
      *> source-format: fixed
      *>---
      *> §2023:8.7.1: the arithmetic operators "shall be preceded by a
      *> space and followed by a space except that no space is required
      *> between a left parenthesis and a unary operator or between a
      *> unary operator and a left parenthesis." The marked line has a
      *> space before the operator - and none after it. (Read as the
      *> literal -1, the operand A would be followed by an operand.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RD6C148A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC S9(4) VALUE 6.
       01  B PIC S9(4) VALUE 3.
       01  R PIC S9(4).
       01  E PIC -(4)9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = A * B
           MOVE R TO E
           DISPLAY E
<<         COMPUTE R = A -1
           MOVE R TO E
           DISPLAY E
           COMPUTE R = A + B
           MOVE R TO E
           DISPLAY E
           COMPUTE R = - A + B
           MOVE R TO E
           DISPLAY E
           STOP RUN.
