      *>--- conformance-case
      *> id: suite14-dynamic-length-picture-two-positions
      *> rules: [SR-13.18.19.3-1, 2014-SR-13.18.19.2-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_dynamic_length_one_symbol
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:13.18.19.2 SR1: "The character-string specified in that
      *> PICTURE clause shall be one instance of the picture symbol 'N',
      *> or 'X'."
      *> The PICTURE clause of the dynamic-length item is XX, which is
      *> not one instance of N or X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WF07V0R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 D PIC XX DYNAMIC LENGTH.
       01 E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "Z" TO E
           DISPLAY E
           STOP RUN.
