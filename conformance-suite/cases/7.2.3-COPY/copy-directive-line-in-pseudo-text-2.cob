      *>--- conformance-case
      *> id: copy-directive-line-in-pseudo-text-2
      *> rules: [SR-7.2.3.3-10, 2014-SR-7.2.2.2-12, 2002-SR-7.1.2.2-13]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: copy_replacing_without_a_directive
      *> files: [CPWHOLE.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR10 (§2014:7.2.2.2 SR12, §2002:7.1.2.2 SR13):
      *> "Compiler directive lines shall not be specified within
      *> pseudo-text-1, pseudo-text-2, partial-word-1, or
      *> partial-word-2." The marked line stands in pseudo-text-2.
      *> Pseudo-text-1 occurs nowhere in the library text, so that the
      *> directive is not brought there and the marked line is the only
      *> fault.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPWH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CPWHOLE REPLACING ==PIX== BY ==PICTURE
<<     >>PAGE
           ==.
       PROCEDURE DIVISION.
           DISPLAY AA-X
           STOP RUN.
