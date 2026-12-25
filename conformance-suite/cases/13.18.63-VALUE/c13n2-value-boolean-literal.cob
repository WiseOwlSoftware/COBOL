      *>--- conformance-case
      *> id: c13n2-value-boolean-literal
      *> rules: [SR-13.18.63.3-10, 2002-SR-13.16.61.2-6,
      *>    2014-SR-13.18.63.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13n2-value-boolean-literal-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR10: "If the category of the subject of the
      *> entry is boolean, literals in the VALUE clause shall be boolean
      *> literals. Boolean literals in the VALUE clause of an elementary
      *> item shall not exceed the size indicated by an explicit PICTURE
      *> clause. Boolean literals in the VALUE clause of a bit group item
      *> shall not exceed the size of the group item." (§2002:13.16.61.2
      *> SR6 and §2014:13.18.63.2 SR6 say the same.)
      *> This leg: the literal of a boolean item is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2416728B8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 W-B PIC 1(4) VALUE "0101".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
