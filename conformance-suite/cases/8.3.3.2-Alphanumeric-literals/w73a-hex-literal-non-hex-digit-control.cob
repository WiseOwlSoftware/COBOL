      *>--- conformance-case
      *> id: w73a-hex-literal-non-hex-digit-control
      *> rules: [SR-8.3.3.2.3-5, SR-8.3.3.1-p3, 2014-SR-8.3.1.2.1.2-5,
      *>    2014-SR-8.3.1.2-p3, 2014-FMT-8.3.1.2.1.1, 2014-SR-8.1.2-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of
      *> w73a-hex-literal-non-hex-digit:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGW73AHX-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "ZZZ".
       PROCEDURE DIVISION.
           DISPLAY "GG".
           STOP RUN.
