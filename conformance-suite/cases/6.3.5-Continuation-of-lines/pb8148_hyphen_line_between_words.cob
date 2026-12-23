      *>--- conformance-case
      *> id: pb8148_hyphen_line_between_words
      *> rules: [SR-6.3.5-2,
      *>     1985-SR-IV.7.2.2-p2,
      *>     1985-SR-IV.7.2.3-p1,
      *>     2002-SR-6.2.5-p1, 2014-SR-6.3.5-p1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> A continuation line whose program-text area is all spaces,
      *> where no literal is open. The text of the line is appended to
      *> the line it continues (§2023:6.5 GR6; §1985:IV.7.2.2), and it
      *> has none: between complete words it changes nothing, whatever
      *> follows it. It displays BETWEEN and AFTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8148W.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY
      -
               "BETWEEN".
           DISPLAY "AFTER"
      -
      -    .
           STOP RUN.
