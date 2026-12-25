      *>--- conformance-case
      *> id: numeric-literal-size-is-its-digits-85
      *> rules: [1985-GR-IV.4.2.2.2.2-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.2.2 GR4: "The size of a numeric literal in
      *> standard data format characters is equal to the number of
      *> digits in the string of characters as specified by the user."
      *> 007 has three digits, so a move to an alphanumeric item of
      *> five positions stores 007 and two spaces, not 7 and four. The
      *> value of 007 is that of 7: the second line shows the
      *> comparison of the two.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITSIZE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(5) VALUE "*****".
       01  N PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 007 TO X.
           DISPLAY "[" X "]".
           IF N = 007 DISPLAY "SEVEN" ELSE DISPLAY "NOT SEVEN".
           STOP RUN.
