      *>--- conformance-case
      *> id: perform-varying-alphanumeric-identifier-control
      *> rules: [2002-SR-14.8.27.2-2, 1985-SR-VI.6.21.3-4,
      *>    2014-SR-14.9.27.2-2, SR-14.9.28.3-2]
      *> source-format: fixed
      *> accept: {from: 85}
      *>---
      *> The control of
      *> perform-varying-alphanumeric-identifier:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFVAI-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 X PIC X VALUE "1".
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1 VARYING N FROM 1 BY 1 UNTIL N = 2.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
