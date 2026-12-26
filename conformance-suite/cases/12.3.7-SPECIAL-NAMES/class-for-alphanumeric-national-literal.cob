      *>--- conformance-case
      *> id: class-for-alphanumeric-national-literal
      *> rules: [SR-12.3.7.3-17, 2014-SR-12.3.6.2-17,
      *>    2002-SR-12.2.6.2-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: class-for-alphanumeric-national-literal-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR17 b): "When the ALPHANUMERIC phrase is
      *> specified or implied:" 3. "Each noninteger literal shall be an
      *> alphanumeric literal." (§2014:12.3.6.2 SR17 b) the same.)
      *> The phrase is specified, and the literal is national.
      *> Fails if the literals are checked only where the phrase is
      *> implied.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSEXA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CLASS CZ FOR ALPHANUMERIC IS N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       01 Y PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           IF X IS CZ DISPLAY "X IN CZ" ELSE DISPLAY "X OUT" END-IF
           IF Y IS CZ DISPLAY "Y IN CZ" ELSE DISPLAY "Y OUT" END-IF
           STOP RUN.
