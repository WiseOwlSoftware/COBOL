      *>--- conformance-case
      *> id: 2014-SR-7_2_2_2-12-2
      *> rules: [2014-SR-7.2.2.2-12, SR-7.2.3.3-10, 2002-SR-7.1.2.2-13]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: copy_leading_without_a_directive
      *> files: [LB9.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR10 (§2014:7.2.2.2 SR12, §2002:7.1.2.2 SR13):
      *> "Compiler directive lines shall not be specified within
      *> pseudo-text-1, pseudo-text-2, partial-word-1, or
      *> partial-word-2." The marked line stands in partial-word-2.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPLEAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY LB9 REPLACING LEADING ==AA== BY ==CC
<<     >>PAGE
           ==.
       PROCEDURE DIVISION.
           DISPLAY CC-X
           STOP RUN.
