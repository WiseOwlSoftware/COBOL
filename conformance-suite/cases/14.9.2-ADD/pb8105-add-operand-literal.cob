      *>--- conformance-case
      *> id: pb8105-add-operand-literal
      *> rules: [1985-SR-VI.6.6.3-2, 2002-SR-14.8.2.2-3,
      *>    2014-SR-14.9.2.2-3, SR-14.9.2.3-3, 1985-SR-IV.4.2.2.2.2-3,
      *>    1985-GR-IV.4.2.2.2.1.3-3]
      *> flag: {kind: syntax, at: {from: 85}, why: "The category of a
      *>    literal is seen in the source text, and a syntax rule of
      *>    ADD asks for a numeric one"}
      *> control: pb8105-add-operand-literal-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.2.3 (§2014:14.9.2.2, §2002:14.8.2.2) SR3
      *> (§1985:VI.6.6.3 SR2): literal-1 and literal-2 shall be numeric
      *> literals. literal-1 is alphanumeric. The control writes a
      *> numeric one. §1985:IV.4.2.2.2.1.3 GR3: "All nonnumeric
      *> literals are of category alphanumeric", one of digits too.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8105D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 100.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         ADD "5" TO N
           STOP RUN.
