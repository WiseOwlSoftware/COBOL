      *>--- conformance-case
      *> id: copy-without-its-period-control
      *> rules: [FMT-7.2.3.2, 2014-FMT-7.2.2.1, 2002-FMT-7.1.2.1,
      *>    1985-SR-XII.2.3-2]
      *> accept: {from: 85}
      *> files: [M28CPY.cpy]
      *> source-format: fixed
      *>---
      *> The control of copy-without-its-period: the period is there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28CNK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(6) VALUE "BEFORE".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY M28CPY. DISPLAY W.
           STOP RUN.
