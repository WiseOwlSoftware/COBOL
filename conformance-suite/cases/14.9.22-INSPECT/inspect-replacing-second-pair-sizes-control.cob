      *>--- conformance-case
      *> id: inspect-replacing-second-pair-sizes-control
      *> rules: [SR-14.9.22.3-6, 2014-SR-14.9.21.2-6,
      *>    2002-SR-14.8.21.2-6, 1985-SR-VI.6.18.3-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of inspect-replacing-second-pair-sizes: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPAI2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "ABBA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT V REPLACING ALL "A" BY "C" ALL "BB" BY "DE".
           DISPLAY V.
           STOP RUN.
