      *>--- conformance-case
      *> id: add-later-literal-nonnumeric
      *> rules: [1985-SR-VI.6.6.3-2, 2002-SR-14.8.2.2-3,
      *>    2014-SR-14.9.2.2-3, SR-14.9.2.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb8105-add-operand-literal-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.2.3 SR3 (§2014:14.9.2.2 SR3, §2002:14.8.2.2 SR3):
      *> "Literal-1 and literal-2 shall be numeric literals." The first
      *> literal-1 is numeric and the second is alphanumeric. A compiler
      *> that looks at the first addend alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDLATER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 100.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         ADD 1 "5" TO N
           STOP RUN.
