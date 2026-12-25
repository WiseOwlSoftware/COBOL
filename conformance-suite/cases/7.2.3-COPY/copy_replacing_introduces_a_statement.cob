      *>--- conformance-case
      *> id: copy_replacing_introduces_a_statement
      *> rules: [GR-7.2.3.4-13, 2014-GR-7.2.2.3-14, 2002-GR-7.1.2.3-15]
      *> accept: {from: 2002}
      *> files: [CPYSPOT.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.4 GR13 (§2014:7.2.2.3 GR14, §2002:7.1.2.3 GR15):
      *> "The replacing action of a COPY statement shall not introduce a
      *> COPY statement, a SOURCE FORMAT directive, a comment, or a
      *> blank line." Pseudo-text-2 is a DISPLAY statement, which is
      *> none of these.
      *> The control of 2 flagged tests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPINTRO.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY CPYSPOT REPLACING ==QQSPOT== BY ==DISPLAY "X".==.
           STOP RUN.
