      *>--- conformance-case
      *> id: value-numeric-literal-without-picture
      *> rules: [SR-13.16.3-9, 2014-SR-13.16.2-9,
      *>    2002-SR-13.14.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-numeric-literal-without-picture-ok
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR9 (§2014:13.16.2 SR9, §2002:13.14.2 SR9): "The
      *> PICTURE clause may be omitted for an elementary item when an
      *> alphanumeric, boolean, or national literal" is specified in its
      *> VALUE clause.
      *> 5 is a numeric literal, so W needs a PICTURE clause. A compiler
      *> that lets it go beside every VALUE clause, and implies a
      *> numeric picture, accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A06VNL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
