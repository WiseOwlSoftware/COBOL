      *>--- conformance-case
      *> id: copy-empty-pseudo-text-1
      *> rules: [SR-7.2.3.3-6, 2014-SR-7.2.2.2-6, 2002-SR-7.1.2.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: copy_replacing_without_a_directive
      *> files: [CPWHOLE.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR6 (§2014:7.2.2.2 SR6, §2002:7.1.2.2 SR6):
      *> "Pseudo-text-1 shall contain one or more text-words, at least
      *> one of which shall be neither a separator comma nor a separator
      *> semicolon." The one on the marked line has no text-word.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPWH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     COPY CPWHOLE REPLACING ==== BY ==PICTURE==.
       PROCEDURE DIVISION.
           DISPLAY AA-X
           STOP RUN.
