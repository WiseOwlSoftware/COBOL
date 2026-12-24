      *>--- conformance-case
      *> id: copy-numeric-literal-for-the-text-name
      *> rules: [SR-7.2.3.3-5, 2014-SR-7.2.2.2-5, 2002-SR-7.1.2.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: copy_replacing_without_a_directive
      *> files: [123.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR5: "Literal-1 and literal-2 shall be
      *> alphanumeric literals." The one on the marked line is numeric.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPWH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     COPY 123.
       PROCEDURE DIVISION.
           DISPLAY AA-X
           STOP RUN.
