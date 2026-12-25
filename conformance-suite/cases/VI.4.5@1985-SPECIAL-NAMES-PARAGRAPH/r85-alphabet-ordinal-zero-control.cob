      *>--- conformance-case
      *> id: r85-alphabet-ordinal-zero-control
      *> rules: [1985-SR-VI.4.5.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR4: "a. If numeric, must be unsigned integers
      *> and must have a value within the range of one through the
      *> maximum number of characters in the native character set." The
      *> program without the violation; the control of
      *> r85-alphabet-ordinal-zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAPC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALF IS 1 THRU 5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
