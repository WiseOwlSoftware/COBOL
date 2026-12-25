      *>--- conformance-case
      *> id: c13n2-content-thru-boolean
      *> rules: [SR-13.18.63.3-36, SR-13.18.63.3-29,
      *>    2014-SR-13.18.63.2-24, 2002-SR-13.16.61.2-21]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13n2-content-thru-boolean-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR36: "Syntax rules 10, 11, 13, 17, 26, 27, 28, 29,
      *> 30, and 31 above apply." (FORMAT 5)
      *> SR29: "If the category of the subject of the entry is boolean, the
      *> THROUGH phrase shall not be specified." (§2002:13.16.61.2 SR21 and
      *> §2014:13.18.63.2 SR24 say the same.)
      *> This leg: THRU in a content-validation entry of a boolean item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2CTB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 B        PIC 1(4).
<<           88 VALUES B"0000" THRU B"0011" INVALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
