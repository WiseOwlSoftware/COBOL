      *>--- conformance-case
      *> id: value-alphanumeric-literal-national-content-entry
      *> rules: [SR-13.18.63.3-5, 2014-SR-13.18.63.2-5,
      *>    2002-SR-13.16.61.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-literal-fits-content-entry-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR5 and §2014:13.18.63.2 SR5: "If the item is
      *> of class national, literals in the VALUE clause shall be
      *> national literals." §2023:13.18.63.3 SR5 says it of the
      *> categories. The rule is one of all formats.
      *> Here format 5: U2 is national, the literal alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VD2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U1 PIC S9.
           88  VALUE +5 VALID.
       01  U2 PIC N(3).
<<         88  VALUE "ABC" VALID.
       01  U3 PIC ZZ9 USAGE DISPLAY.
           88  VALUE "  1" VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
