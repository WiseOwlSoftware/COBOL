      *>--- conformance-case
      *> id: pb1384-directive-within-copy
      *> rules: [SR-7.3.3-8, 2014-SR-7.3.2-8, 2002-SR-7.2.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: copy_replacing_without_a_directive
      *> files: [CPWHOLE.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.3.3 SR8 b): a compiler directive may be specified
      *> anywhere except "within a source text manipulation statement".
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPWH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY
<<     >>DEFINE VV AS 1
           CPWHOLE.
       PROCEDURE DIVISION.
           DISPLAY "TEXT"
           STOP RUN.
