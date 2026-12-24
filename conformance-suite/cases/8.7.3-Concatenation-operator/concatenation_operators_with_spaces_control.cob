      *>--- conformance-case
      *> id: concatenation_operators_with_spaces_control
      *> rules: [SR-8.7.3-p1, 2014-SR-8.7.3-p1, 2002-SR-8.7.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.7.3: "The concatenation operator is the COBOL
      *> character '&', which shall be immediately preceded and
      *> followed by a separator space." §2002:8.7.3 and §2014:8.7.3
      *> have the same words.
      *> The control of the refusals of an operator without one of its
      *> spaces: "AB" & "CD" is ABCD, and an item that receives a
      *> concatenation of figurative constants holds spaces.
      *> Fails if an operator with its spaces is refused, or joins its
      *> operands in another way.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1CATSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(4).
       01  Y PIC X(2).
       01  Z PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" & "CD" TO X
           MOVE SPACE & SPACE TO Y
           MOVE SPACE & "Q" TO Z
           DISPLAY "[" X "][" Y "][" Z "]"
           STOP RUN.
