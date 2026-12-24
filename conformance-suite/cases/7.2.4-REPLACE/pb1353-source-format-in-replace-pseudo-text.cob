      *>--- conformance-case
      *> id: pb1353-source-format-in-replace-pseudo-text
      *> rules: [SR-7.2.4.3-10, SR-7.3.3-8, 2014-SR-7.2.3.2-10,
      *>    2014-SR-7.3.2-8, 2002-SR-7.1.3.2-11, 2002-SR-7.2.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: replace_after_a_space_without_a_directive
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.3 SR10: "Compiler directive lines shall not be
      *> specified within pseudo-text-1, pseudo-text-2, partial-word-1,
      *> or partial-word-2." §2023:7.3.3 SR8 b): a compiler directive
      *> may be specified anywhere except "within a source text
      *> manipulation statement".
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       01 BBB PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
           DISPLAY AAA.
           CONTINUE.
       REPLACE ==XX1== BY ==BBB
<<     >>SOURCE FORMAT FIXED
           ==.
           DISPLAY BBB.
           STOP RUN.
