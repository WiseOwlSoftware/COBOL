      *>--- conformance-case
      *> id: pb1280-redefines-after-picture-ok
      *> rules: [SR-13.16.3-4, SR-13.18.44.3-1, 2014-SR-13.16.2-4,
      *>    2014-SR-13.18.44.2-1, 2014-FMT-13.18.44.1,
      *>    1985-SR-VI.5.3.3-2, FMT-13.16.2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb1280-redefines-after-picture:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1280N2-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       01 B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
