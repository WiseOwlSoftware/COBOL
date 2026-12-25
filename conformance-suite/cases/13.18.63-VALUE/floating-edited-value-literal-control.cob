      *>--- conformance-case
      *> id: floating-edited-value-literal-control
      *> rules: [SR-13.18.63.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of floating-edited-value-of-a-fixed-literal: the
      *> same program without the violation. §2023:13.18.63.3 SR6: the
      *> floating-point literal is converted by the rules of MOVE and
      *> loses no digit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALEDG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 NE1 PIC 9.9(5)E+99 VALUE 1.25E+1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY NE1.
           STOP RUN.
