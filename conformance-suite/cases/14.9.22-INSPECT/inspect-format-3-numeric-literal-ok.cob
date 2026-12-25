      *>--- conformance-case
      *> id: inspect-format-3-numeric-literal-ok
      *> rules: [1985-SR-VI.6.18.3-3, 2002-SR-14.8.21.2-3,
      *>    2014-SR-14.9.21.2-3, SR-14.9.22.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of inspect-format-3-numeric-literal: the same
      *> program with the violation removed. Two 1 are counted, and
      *> each becomes 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSF3NL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X(4) VALUE "1212".
       01 C1 PIC 9 VALUE 0.
       01 CE PIC Z.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT Y TALLYING C1 FOR ALL "1" REPLACING ALL "1" BY "3".
           MOVE C1 TO CE.
           DISPLAY Y " " CE.
           STOP RUN.
