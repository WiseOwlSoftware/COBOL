      *>--- conformance-case
      *> id: pb3567-value-plus-literal-unsigned-subject
      *> rules: [SR-13.18.63.3-3, 2002-SR-13.16.61.2-3,
      *>    2014-SR-13.18.63.2-3, 1985-SR-VI.5.15.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb3567-value-plus-literal-unsigned-subject-ok
      *> source-format: fixed
      *>---
      * §2023:13.18.63.3 SR3: "If a signed numeric literal is specified,
      * the subject of the entry shall be either a signed numeric data
      * item or a numeric-edited data item with a representation of a
      * sign." (§2002:13.16.61.2 SR3 and §2014:13.18.63.2 SR3: "shall be a
      * signed numeric data item".)
      * U1 is an unsigned numeric item; its signed literal is the
      * violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3567PLUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 U1 PIC 9(4) VALUE +5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE"
           STOP RUN.
