      *>--- conformance-case
      *> id: pb1353-source-format-in-copy-pseudo-text
      *> rules: [SR-7.2.3.3-10, SR-7.3.3-8, 2014-SR-7.2.2.2-12,
      *>    2014-SR-7.3.2-8, 2002-SR-7.1.2.2-13, 2002-SR-7.2.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: copy_replacing_without_a_directive
      *> files: [CPWHOLE.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR10: "Compiler directive lines shall not be
      *> specified within pseudo-text-1, pseudo-text-2, partial-word-1,
      *> or partial-word-2." §2023:7.3.3 SR8 b): a compiler directive
      *> may be specified anywhere except "within a source text
      *> manipulation statement".
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPWH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CPWHOLE REPLACING ==PIC
<<     >>SOURCE FORMAT FIXED
           == BY ==PICTURE==.
       PROCEDURE DIVISION.
           DISPLAY AA-X
           STOP RUN.
