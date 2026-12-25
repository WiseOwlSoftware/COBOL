      *>--- conformance-case
      *> id: 2014-SR-13_16_2-9-3
      *> rules: [2014-SR-13.16.2-9, SR-13.16.3-9, 2002-SR-13.14.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_16_2-9-3-control
      *> source-format: fixed
      *>---
      *> §2014:13.16.2 SR9 (§2002:13.14.2 SR9, §2023:13.16.3 SR9): the
      *> PICTURE clause may be omitted when a literal "is specified in
      *> the data-item format of the VALUE clause". The VALUE clause of
      *> A has the FROM phrase, so it is of the table format, and
      *> nothing implies a PICTURE clause for A. Fails if the picture
      *> is taken from the literals of either format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S9TF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         05  A OCCURS 2 VALUES ARE "AB" "CD" FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A (1) "/" A (2)
           STOP RUN.
