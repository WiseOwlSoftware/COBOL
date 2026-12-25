      *>--- conformance-case
      *> id: c13n2-content-boolean-alnum-literal
      *> rules: [SR-13.18.63.3-36, SR-13.18.63.3-10,
      *>    2014-SR-13.18.63.2-6, 2002-SR-13.16.61.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13n2-content-boolean-alnum-literal-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR36: "Syntax rules 10, 11, 13, 17, 26, 27, 28, 29,
      *> 30, and 31 above apply." (FORMAT 5)
      *> SR10: "If the category of the subject of the entry is boolean, literals
      *> in the VALUE clause shall be boolean literals." (§2002:13.16.61.2 SR6
      *> and §2014:13.18.63.2 SR6 say the same of this format.)
      *> This leg: an alphanumeric literal in a content-validation entry of a
      *> boolean item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2CBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 B        PIC 1(4).
<<           88 VALUE "1010" INVALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
