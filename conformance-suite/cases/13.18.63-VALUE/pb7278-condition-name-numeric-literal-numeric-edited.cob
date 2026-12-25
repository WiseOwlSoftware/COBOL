      *>--- conformance-case
      *> id: pb7278-condition-name-numeric-literal-numeric-edited
      *> rules: [SR-13.18.63.3-6, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: condition-name-literal-is-the-edited-image-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR6: "If the item is of category
      *> numeric-edited, then, subject to Syntax rules 2 and 3,
      *> literals in formats 1, 2, and 4 of the VALUE clause may be
      *> numeric". Format 3, the condition-name, is not in the list, so
      *> its literal is the edited image, of the class of the item
      *> (SR7). In 2002 and 2014 the item is of class alphanumeric, and
      *> "literals in the VALUE clause shall be alphanumeric literals"
      *> (§2002:13.16.61.2 SR4, §2014:13.18.63.2 SR4).
      *> Literal-2 is numeric. A compiler that converts a numeric
      *> literal in every format accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7278CONDNE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC ZZ9.99.
<<         88  A-TEN VALUE 10.
       PROCEDURE DIVISION.
       MAIN-P.
           SET A-TEN TO TRUE.
           DISPLAY "A=[" WS-A "]".
           STOP RUN.
