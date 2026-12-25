      *>--- conformance-case
      *> id: arithmetic_operators_with_spaces_control
      *> rules: [SR-8.7.1-p1, 2014-SR-8.7.1-p1, 2002-SR-8.7.1-p1,
      *>    1985-SR-VI.6.2.2-p1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:8.7.1: the arithmetic operators "shall be preceded by a
      *> space and followed by a space except that no space is required
      *> between a left parenthesis and a unary operator or between a
      *> unary operator and a left parenthesis." §2002:8.7.1 and
      *> §2014:8.7.1 have the same words.
      *> The control of the four refusals of an operator without one of
      *> its spaces: 6 * 3 is 18, 6 - 1 is 5, 6 + 3 is 9 and - 6 + 3 is
      *> -3.
      *> Fails if one of the operators with its spaces is refused or
      *> does another operation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1OPSPC.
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
           COMPUTE R = A - 1
           MOVE R TO E
           DISPLAY E
           COMPUTE R = A + B
           MOVE R TO E
           DISPLAY E
           COMPUTE R = - A + B
           MOVE R TO E
           DISPLAY E
           STOP RUN.
