      *>--- conformance-case
      *> id: suite02-floating-significand
      *> rules: [2002-GR-13.16.38.3-12]
      *> flag: {kind: syntax, at: [2002], why: "the general rule
      *>    states which character-strings are valid"}
      *> control: suite02_picture_floating_forms
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR12 b): "Neither floating insertion
      *> editing nor zero suppression with replacement shall be
      *> specified for the significand." The two plus signs are a
      *> floating insertion string.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02FSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  E1 PIC ++9E+99.
       01  Z PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY Z
           STOP RUN.
