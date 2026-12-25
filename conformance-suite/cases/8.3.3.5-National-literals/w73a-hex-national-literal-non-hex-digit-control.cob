      *>--- conformance-case
      *> id: w73a-hex-national-literal-non-hex-digit-control
      *> rules: [SR-8.3.3.5.3-4, SR-8.3.3.1-p3, 2014-SR-8.3.1.2-p3,
      *>    2014-FMT-8.3.1.2.4.1, 2014-SR-8.3.1.2.4.2-4,
      *>    2002-SR-8.3.1.2-p3, 2002-SR-8.3.1.2.4.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> w73a-hex-national-literal-non-hex-digit:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGW73ANX-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NX PIC X(4) VALUE "ZZZZ".
       01 NA PIC N(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX(NX"0041") TO NA.
           DISPLAY "OK".
           STOP RUN.
