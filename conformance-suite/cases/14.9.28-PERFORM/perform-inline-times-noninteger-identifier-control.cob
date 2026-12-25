      *>--- conformance-case
      *> id: perform-inline-times-noninteger-identifier-control
      *> rules: [2002-SR-14.8.27.2-2, 2014-SR-14.9.27.2-2,
      *>    SR-14.9.28.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of perform-inline-times-noninteger-identifier: the
      *> same program with F an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFITN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM F TIMES
               DISPLAY "P"
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
