      *>--- conformance-case
      *> id: picture-string-without-a-separator-after-it-85
      *> rules: [1985-SR-IV.4.2.1-p2]
      *> flag: {kind: syntax, at: [85]}
      *> control: picture-string-without-a-separator-after-it-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.1 p2: "PICTURE character-strings are delimited
      *> only by the separators space, comma, semicolon, or period."
      *> No separator stands between X(3) and VALUE, so the
      *> character-string is X(3)VALUE, which is no PICTURE
      *> character-string. Fails if the string ends at the right
      *> parenthesis.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICGLUE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC X(3)VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY A.
           STOP RUN.
