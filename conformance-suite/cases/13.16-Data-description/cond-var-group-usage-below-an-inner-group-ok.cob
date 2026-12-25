      *>--- conformance-case
      *> id: cond-var-group-usage-below-an-inner-group-ok
      *> rules: [2002-SR-13.14.2-22, 2014-SR-13.16.2-24,
      *>    SR-13.16.3-24]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of cond-var-group-usage-below-an-inner-group: every
      *> item of G, Y in the inner group too, is of usage display.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CVINNER-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
       88  G-COND VALUE "AB".
           05  X PIC X(2) VALUE "AB".
           05  H.
               10  Y PIC 9(4) USAGE DISPLAY VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
