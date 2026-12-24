      *>--- conformance-case
      *> id: pb1430-concatenation-operator-spacing
      *> rules: [SR-8.7.3-p1, 2014-SR-8.7.3-p1, 2002-SR-8.7.3-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: concatenation_operators_with_spaces_control
      *> source-format: fixed
      *>---
      *> §2023:8.7.3: "The concatenation operator is the COBOL
      *> character '&', which shall be immediately preceded and
      *> followed by a separator space." The operator of the marked
      *> line has no space on either side. Its operands are figurative
      *> constants (§2023:8.8.3.2 SR1), so no delimiter of a literal
      *> touches it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R33F7961.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(4).
       01  Y PIC X(2).
       01  Z PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" & "CD" TO X
<<         MOVE SPACE&SPACE TO Y
           MOVE SPACE & "Q" TO Z
           DISPLAY "[" X "][" Y "][" Z "]"
           STOP RUN.
