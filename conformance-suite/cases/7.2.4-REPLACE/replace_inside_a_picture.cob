      *>--- conformance-case
      *> id: replace_inside_a_picture
      *> rules: [GR-7.2.4.4-10, 2014-GR-7.2.3.3-10, 2002-GR-7.1.3.3-10,
      *>    2002-GR-7.1.1.4-1, 2014-GR-7.2.1.4-1, GR-7.2.2.5-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.4 GR10 (§2014:7.2.3.3 GR10, §2002:7.1.3.3 GR10):
      *> "additional spaces may be introduced only between text-words
      *> where there already exists a space or a space is assumed". The
      *> parentheses are text-words (§2023:7.2.2.5 item 1), so N3 is
      *> one, and no space stands beside it.
      *> A compiler that puts a space before or after the 3 breaks the
      *> PICTURE character-string X(3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLPIC.
       REPLACE ==N3== BY ==3==.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(N3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" A "]".
           STOP RUN.
