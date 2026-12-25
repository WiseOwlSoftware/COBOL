      *>--- conformance-case
      *> id: 2014-SR-13_18_22_2-3-4
      *> rules: [2014-SR-13.18.22.2-3, SR-13.18.22.3-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13d-external-as-zero-length-control
      *> source-format: fixed
      *>---
      *> §2014:13.18.22.2 SR3 (§2023:13.18.22.3 SR3): "Literal-1 shall
      *> be an alphanumeric or national literal and shall be neither a
      *> figurative constant nor a zero-length literal." The literal of
      *> the marked line is national and has no character.
      *> Fails if the length of alphanumeric literals alone is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  R PIC X(3) IS EXTERNAL AS N"".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK"
           STOP RUN.
