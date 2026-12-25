      *>--- conformance-case
      *> id: r85-class-ordinal-zero
      *> rules: [1985-SR-VI.4.5.3-11]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-class-ordinal-zero-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR11: "a. If numeric, must be unsigned integers
      *> and must have a value within the range of one through the
      *> maximum number of characters in the native character set." The
      *> rule is of the literals of the literal-4 phrase. The literal 0
      *> is below the range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAKF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CLASS CLS-1 IS 0 THRU 5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
