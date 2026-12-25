      *>--- conformance-case
      *> id: 2014-SR-13_16_2-9-3
      *> rules: [2014-SR-13.16.2-9, SR-13.16.3-9, 2002-SR-13.14.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_16_2-9-3-ok
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR9 (§2014:13.16.2 SR9, §2002:13.14.2 SR9): "The
      *> PICTURE clause may be omitted for an elementary item when an
      *> alphanumeric, boolean, or national literal" is specified "in the
      *> data-item format of the VALUE clause". The VALUE clause of A has
      *> the table format, with a FROM phrase, so A needs a PICTURE
      *> clause. A compiler that implies a picture from the literal of
      *> either format accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S9TF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         05  A OCCURS 2 VALUE "AB" "CD" FROM (1).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
