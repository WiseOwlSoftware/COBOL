      *>--- conformance-case
      *> id: inspect-converting-zero-length-to-control
      *> rules: [2014-SR-14.9.21.2-3, SR-14.9.22.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of
      *> inspect-converting-zero-length-to:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INZLCT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "AAXAA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT X CONVERTING "A" TO "B".
           DISPLAY X.
           STOP RUN.
