      *>--- conformance-case
      *> id: concatenation-operator-no-space-after
      *> rules: [SR-8.7.3-p1, 2014-SR-8.7.3-p1, 2002-SR-8.7.3-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: concatenation_operators_with_spaces_control
      *> source-format: fixed
      *>---
      *> §2023:8.7.3: "The concatenation operator is the COBOL
      *> character '&', which shall be immediately preceded and
      *> followed by a separator space." The operator of the marked
      *> line has a space before it and none after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R3B62AA8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(4).
       01  Y PIC X(2).
       01  Z PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" & "CD" TO X
           MOVE SPACE & SPACE TO Y
<<         MOVE SPACE &"Q" TO Z
           DISPLAY "[" X "][" Y "][" Z "]"
           STOP RUN.
