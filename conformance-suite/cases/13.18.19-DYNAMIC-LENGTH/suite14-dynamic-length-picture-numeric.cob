      *>--- conformance-case
      *> id: suite14-dynamic-length-picture-numeric
      *> rules: [SR-13.18.19.3-1, 2014-SR-13.18.19.2-1,
      *>    GR-8.5.1.10.1-p1, 2014-GR-8.5.1.7-p1]
      *> flag: {kind: syntax, at: {from: 2014}, why: "the PICTURE and
      *>    the DYNAMIC LENGTH clause are in one entry"}
      *> control: suite14_dynamic_length_one_symbol
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:13.18.19.2 SR1: "The character-string specified in that
      *> PICTURE clause shall be one instance of the picture symbol 'N',
      *> or 'X'."
      *> The PICTURE clause of the dynamic-length item is 9, which is
      *> not one instance of N or X. A numeric item is no
      *> dynamic-length item: "A dynamic-length elementary item may be
      *> category alphanumeric or national" (§2023:8.5.1.10.1,
      *> §2014:8.5.1.7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6298R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 D PIC 9 DYNAMIC LENGTH.
       01 E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "Z" TO E
           DISPLAY E
           STOP RUN.
