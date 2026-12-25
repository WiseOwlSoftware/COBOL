      *>--- conformance-case
      *> id: copy-replacing-introduces-a-copy-statement
      *> rules: [GR-7.2.3.4-13, 2014-GR-7.2.2.3-14, 2002-GR-7.1.2.3-15,
      *>    SR-7.2.3.3-1, 2014-SR-7.2.2.2-1, 2002-SR-7.1.2.2-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The text breaks
      *>    syntax rule 1 of the COPY statement in each edition"}
      *> control: copy_replacing_introduces_a_statement
      *> files: [CPYSPOT.cpy, CPYINNR.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.4 GR13 (§2014:7.2.2.3 GR14, §2002:7.1.2.3 GR15):
      *> "The replacing action of a COPY statement shall not introduce a
      *> COPY statement, a SOURCE FORMAT directive, a comment, or a
      *> blank line." Pseudo-text-2 is a COPY statement. A syntax rule
      *> forbids the same text: "a COPY statement shall not appear
      *> within a COPY statement" (§2023:7.2.3.3 SR1, §2014:7.2.2.2 SR1,
      *> §2002:7.1.2.2 SR1).
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPINTRO.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY CPYSPOT REPLACING ==QQSPOT== BY ==COPY CPYINNR.==.
           STOP RUN.
