      *>--- conformance-case
      *> id: copy-replacing-introduces-a-source-format-directive
      *> rules: [GR-7.2.3.4-13, 2014-GR-7.2.2.3-14, 2002-GR-7.1.2.3-15,
      *>    SR-7.2.3.3-10, 2014-SR-7.2.2.2-12, 2002-SR-7.1.2.2-13]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The text breaks
      *>    the syntax rule on directive lines in pseudo-text in each
      *>    edition"}
      *> control: copy_replacing_introduces_a_statement
      *> files: [CPYSPOT.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.4 GR13 (§2014:7.2.2.3 GR14, §2002:7.1.2.3 GR15):
      *> "The replacing action of a COPY statement shall not introduce a
      *> COPY statement, a SOURCE FORMAT directive, a comment, or a
      *> blank line." Pseudo-text-2 has a SOURCE FORMAT directive. A
      *> syntax rule forbids the same text: "Compiler directive lines
      *> shall not be specified within pseudo-text-1, pseudo-text-2,
      *> partial-word-1, or partial-word-2" (§2023:7.2.3.3 SR10,
      *> §2014:7.2.2.2 SR12, §2002:7.1.2.2 SR13).
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPINTRO.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY CPYSPOT REPLACING ==QQSPOT== BY ==DISPLAY "X".
<<     >>SOURCE FORMAT IS FIXED
           ==.
           STOP RUN.
