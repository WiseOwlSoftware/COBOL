      *>--- conformance-case
      *> id: pb3233-inspect-figurative-literal1-size-control
      *> rules: [SR-14.9.22.3-3, SR-14.9.22.3-6,
      *>    2014-SR-14.9.21.2-6, 2002-SR-14.8.21.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb3233-inspect-figurative-literal1-size: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG3233R1C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "A B C ".
       PROCEDURE DIVISION.
           INSPECT X REPLACING ALL SPACE BY "Q".
           DISPLAY X.
           STOP RUN.
