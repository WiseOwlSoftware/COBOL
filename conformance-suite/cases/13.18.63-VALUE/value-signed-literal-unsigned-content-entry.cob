      *>--- conformance-case
      *> id: value-signed-literal-unsigned-content-entry
      *> rules: [SR-13.18.63.3-3, 2014-SR-13.18.63.2-3,
      *>    2002-SR-13.16.61.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-literal-fits-content-entry-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR3 and §2014:13.18.63.2 SR3: "If a signed
      *> numeric literal is specified, the subject of the entry shall
      *> be a signed numeric data item." §2023:13.18.63.3 SR3 adds the
      *> numeric-edited item with a representation of a sign. The rule
      *> is one of all formats. The literal is +5, which the PICTURE
      *> clause can hold, so only its sign is wrong.
      *> Here format 5: U1 has no sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VD1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U1 PIC 9.
<<         88  VALUE +5 VALID.
       01  U2 PIC N(3).
           88  VALUE N"ABC" VALID.
       01  U3 PIC ZZ9 USAGE DISPLAY.
           88  VALUE "  1" VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
