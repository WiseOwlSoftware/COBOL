      *>--- conformance-case
      *> id: alphabet-two-characters-before-also
      *> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14,
      *>    2002-SR-12.2.6.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: alphabet-literal-with-also-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR14 b 3 (§2014:12.3.6.2 SR14 b 3,
      *> §2002:12.2.6.2 SR14 b 3): "Each alphanumeric literal, when
      *> a THROUGH or ALSO phrase is specified, shall be one
      *> character in length." The literal before ALSO has two
      *> characters.
      *> Fails if a compiler checks the literal after ALSO only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108TB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET AL IS "AB" ALSO "C".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
