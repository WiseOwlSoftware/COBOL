      *>--- conformance-case
      *> id: l1-initialize-replacing-category-repeat-control
      *> rules: [SR-14.9.20.3-6, 2014-SR-14.9.19.2-5,
      *>    2002-SR-14.8.19.2-5, 1985-SR-VI.6.17.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> l1-initialize-replacing-category-repeat:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1INIREP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 G-N1 PIC 9(3).
           05 G-A1 PIC X(3).
           05 G-N2 PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE G
               REPLACING NUMERIC DATA BY 7
                         ALPHANUMERIC DATA BY "ABC"
                         .
           DISPLAY G-N1 G-A1 G-N2.
           STOP RUN.
