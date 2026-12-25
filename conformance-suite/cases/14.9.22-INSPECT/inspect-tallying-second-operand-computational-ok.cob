      *>--- conformance-case
      *> id: inspect-tallying-second-operand-computational-ok
      *> rules: [1985-SR-VI.6.18.3-2, 2002-SR-14.8.21.2-2,
      *>    2014-SR-14.9.21.2-2, SR-14.9.22.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of inspect-tallying-second-operand-computational:
      *> the same program with the violation removed. X is A1A0: two A
      *> and one 1 are counted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSTL2C-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "A1A0".
       01 CO PIC 9 COMP VALUE 1.
       01 DI PIC 9 VALUE 1.
       01 N PIC 9 VALUE 0.
       01 NE PIC Z.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT X TALLYING N FOR ALL "A" DI.
           MOVE N TO NE.
           DISPLAY NE.
           STOP RUN.
