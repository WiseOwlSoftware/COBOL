      *>--- conformance-case
      *> id: content-entry-numeric-literal-of-an-alphanumeric-item
      *> rules: [SR-13.18.63.3-4, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: content-entry-literals-of-the-category-of-the-item
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR4, for all formats: "If the item is of
      *> category alphabetic, alphanumeric, or alphanumeric-edited
      *> literals in the VALUE clause shall be alphanumeric literals."
      *> (§2014:13.18.63.2 SR4 and §2002:13.16.61.2 SR4 say it of the
      *> classes.) The marked entry has the format of a content
      *> validation, and its item is elementary, so no rule on groups
      *> applies. Fails if the literals of a data item and of a
      *> condition-name alone are compared with the category.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CEVALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U PIC 9.
           88  VALUE 1 VALID.
       01  X PIC X(2).
<<         88  VALUE 12 VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
