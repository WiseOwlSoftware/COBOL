      *>--- conformance-case
      *> id: value-false-alphanumeric-literal-of-a-national-item
      *> rules: [SR-13.18.63.3-5, 2014-SR-13.18.63.2-5,
      *>    2002-SR-13.16.61.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-false-national-literal-of-a-national-item
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR5: "If the item is of category national or
      *> national-edited, literals in the VALUE clause shall be
      *> national literals." §2002:13.16.61.2 SR5 and §2014:13.18.63.2
      *> SR5 say it of an item of class national.
      *> The literal of the VALUE phrase is national and the one of the
      *> FALSE phrase alphanumeric. Fails if the class of the literal
      *> of the FALSE phrase is not checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52FLN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC N(2) VALUE N"AB".
<<        88 C-AB VALUE N"AB" WHEN SET TO FALSE IS "CD".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
