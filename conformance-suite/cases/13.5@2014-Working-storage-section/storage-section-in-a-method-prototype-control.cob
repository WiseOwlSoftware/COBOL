      *>--- conformance-case
      *> id: storage-section-in-a-method-prototype-control
      *> rules: [2014-SR-13.5.2-1, SR-13.5.3-1, 2002-SR-13.4.2-1,
      *>    2014-SR-13.6.2-1, SR-13.6.3-1, 2002-SR-13.5.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_5_2-1 and 2014-SR-13_6_2-1: the same
      *> prototype with the linkage section alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P31SP.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RAN".
           STOP RUN.
       END PROGRAM P31SP.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. P31SPI.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       PROCEDURE DIVISION USING L-N.
       END METHOD PING.
       END INTERFACE P31SPI.
