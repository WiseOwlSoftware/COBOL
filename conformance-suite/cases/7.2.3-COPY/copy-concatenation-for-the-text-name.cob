      *>--- conformance-case
      *> id: copy-concatenation-for-the-text-name
      *> rules: [SR-7.2.3.3-4, 2014-SR-7.2.2.2-4, 2002-SR-7.1.2.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: copy_replacing_without_a_directive
      *> files: [CPW.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR4: "A concatenation expression or figurative
      *> constant shall not be specified for literal-1, or literal-2."
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPWH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     COPY "CPW" & "HOLE".
       PROCEDURE DIVISION.
           DISPLAY AA-X
           STOP RUN.
