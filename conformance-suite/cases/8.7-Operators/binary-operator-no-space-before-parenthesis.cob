      *>--- conformance-case
      *> id: binary-operator-no-space-before-parenthesis
      *> rules: [SR-8.7.1-p1, 2014-SR-8.7.1-p1, 2002-SR-8.7.1-p1,
      *>    1985-SR-VI.6.2.2-p1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: arithmetic_operators_with_spaces_control
      *> source-format: fixed
      *>---
      *> §2023:8.7.1: the arithmetic operators "shall be preceded by a
      *> space and followed by a space except that no space is required
      *> between a left parenthesis and a unary operator or between a
      *> unary operator and a left parenthesis." §2002:8.7.1 and
      *> §2014:8.7.1 have the same words. The operator of the marked
      *> line stands between two operands, so it is the binary minus
      *> and the exception is not for it: a space before it and none
      *> between it and the left parenthesis.
      *> §1985:VI.6.2.2 names no exception: the operators "are
      *> represented by specific characters that must be preceded by a
      *> space and followed by a space."
      *> Fails if every operator may stand next to a parenthesis.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BINPAREN.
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
<<         COMPUTE R = A -(B)
           MOVE R TO E
           DISPLAY E
           COMPUTE R = A + B
           MOVE R TO E
           DISPLAY E
           COMPUTE R = - A + B
           MOVE R TO E
           DISPLAY E
           STOP RUN.
