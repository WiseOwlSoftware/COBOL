      *>--- conformance-case
      *> id: perform-times-noninteger-identifier-control
      *> rules: [2002-SR-14.8.27.2-2, 1985-SR-VI.6.21.3-4,
      *>    2014-SR-14.9.27.2-2, SR-14.9.28.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> perform-times-noninteger-identifier and
      *> perform-times-alphanumeric-identifier:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFTNI-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 X PIC X VALUE "1".
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1 1 TIMES.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
