      *>--- conformance-case
      *> id: c13n2-value-signed-unsigned-edited
      *> rules: [SR-13.18.63.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: c13n2-value-signed-unsigned-edited-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR3: "If a signed numeric literal is specified,
      *> the subject of the entry shall be either a signed numeric data
      *> item or a numeric-edited data item with a representation of a
      *> sign." (§2002:13.16.61.2 SR3 and §2014:13.18.63.2 SR3: "shall be a
      *> signed numeric data item".)
      *> The subject is numeric-edited with no representation of a sign
      *> (PICTURE ZZ9); the control gives it one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C24125F2F5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 E PIC ZZ9 VALUE +5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
