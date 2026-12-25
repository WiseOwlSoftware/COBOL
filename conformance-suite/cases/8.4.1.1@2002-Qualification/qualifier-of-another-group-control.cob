      *>--- conformance-case
      *> id: qualifier-of-another-group-control
      *> rules: [1985-SR-IV.4.3.8.1-L2.4, 2002-SR-8.4.1.1.2-4,
      *>    2014-SR-8.4.1.1.2-4, SR-8.4.2.2.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of qualifier-of-another-group: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALOTH-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-1.
          05 FLD PIC X VALUE "A".
       01 GRP-2.
          05 OTH PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FLD OF GRP-1.
           DISPLAY "OK".
           STOP RUN.
