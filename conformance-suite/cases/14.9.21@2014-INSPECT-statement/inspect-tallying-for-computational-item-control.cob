      *>--- conformance-case
      *> id: inspect-tallying-for-computational-item-control
      *> rules: [1985-SR-VI.6.18.3-2, 2002-SR-14.8.21.2-2,
      *>    2014-SR-14.9.21.2-2, SR-14.9.22.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> inspect-tallying-for-computational-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSCOMP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "0001".
       01 CO PIC 9(4) COMP VALUE 1.
       01 DI PIC 9(4) VALUE 1.
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT X TALLYING N FOR ALL DI.
           DISPLAY "DONE".
           STOP RUN.
