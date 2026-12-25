      *>--- conformance-case
      *> id: all-national-literal-zero-length
      *> rules: [SR-8.3.3.6.3-2, 2014-SR-8.3.1.2.5.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: all_national_and_boolean_literal_control
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.6.3 SR2 (§2014:8.3.1.2.5.2 SR2): "Literal-1 shall
      *> be an alphanumeric, boolean, or national literal, any of which
      *> may be a concatenation expression. The literal shall be neither
      *> a figurative constant nor a zero-length literal."
      *> Literal-1 of the marked statement is a national literal of zero
      *> length.
      *> Fails if the marked line is accepted in silence: a compiler
      *> that asks for the length of an alphanumeric literal alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103ALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC N(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE ALL N"" TO R
           DISPLAY "END"
           STOP RUN.
