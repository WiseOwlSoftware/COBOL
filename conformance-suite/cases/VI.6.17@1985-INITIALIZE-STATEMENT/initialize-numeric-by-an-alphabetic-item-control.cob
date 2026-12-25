      *>--- conformance-case
      *> id: initialize-numeric-by-an-alphabetic-item-control
      *> rules: [1985-SR-VI.6.17.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of initialize-numeric-by-an-alphabetic-item: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITNALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N PIC 9(3) VALUE 7.
           05  X PIC X(3) VALUE "XYZ".
       01  S PIC 9(3) VALUE 123.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INITIALIZE G REPLACING NUMERIC DATA BY S.
           DISPLAY G.
           STOP RUN.
