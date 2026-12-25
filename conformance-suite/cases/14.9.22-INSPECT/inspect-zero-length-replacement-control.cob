      *>--- conformance-case
      *> id: inspect-zero-length-replacement-control
      *> rules: [2014-SR-14.9.21.2-3, SR-14.9.22.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of
      *> inspect-zero-length-replacement:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INZLRP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "AAXAA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT X REPLACING ALL "A" BY "B".
           DISPLAY X.
           STOP RUN.
