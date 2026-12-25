      *>--- conformance-case
      *> id: content-entry-numeric-literal-numeric-edited
      *> rules: [SR-13.18.63.3-6, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: content-entry-literal-is-the-edited-image-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR6: "If the item is of category
      *> numeric-edited, then, subject to Syntax rules 2 and 3,
      *> literals in formats 1, 2, and 4 of the VALUE clause may be
      *> numeric". Format 5, the content-validation entry, is not in
      *> the list. In 2002 and 2014 the item is of class alphanumeric,
      *> and "literals in the VALUE clause shall be alphanumeric
      *> literals" (§2002:13.16.61.2 SR4, §2014:13.18.63.2 SR4).
      *> Literal-5 is numeric. A compiler that refuses a numeric
      *> literal in format 3 alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1V51.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC ZZ9.99.
<<         88  VALUE 10 VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
