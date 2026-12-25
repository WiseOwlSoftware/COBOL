      *>--- conformance-case
      *> id: g2002-hex-national-literal-misgrouped-control
      *> rules: [2002-SR-8.3.1.2.4.2-5, 2014-SR-8.3.1.2.4.2-5,
      *>    SR-8.3.3.5.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> g2002-hex-national-literal-misgrouped:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2NAT05-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           01 N1 PIC N(2).
       PROCEDURE DIVISION.
           MOVE NX"0041" TO N1
           DISPLAY "OK"
           STOP RUN.
