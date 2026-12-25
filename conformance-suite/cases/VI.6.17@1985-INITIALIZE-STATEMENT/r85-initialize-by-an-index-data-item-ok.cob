      *>--- conformance-case
      *> id: r85-initialize-by-an-index-data-item-ok
      *> rules: [1985-SR-VI.6.17.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-initialize-by-an-index-data-item: the same
      *> program with the violation removed. N takes the value 12 of
      *> NN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INIBYIX-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IX USAGE INDEX.
       01  NN PIC 9(4) VALUE 12.
       01  G.
           05  N PIC 9(4).
       01  NE PIC Z(3)9.
       PROCEDURE DIVISION.
       M.
           INITIALIZE G REPLACING NUMERIC DATA BY NN.
           MOVE N TO NE.
           DISPLAY NE.
           STOP RUN.
