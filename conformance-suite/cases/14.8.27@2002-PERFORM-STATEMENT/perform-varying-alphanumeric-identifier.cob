      *>--- conformance-case
      *> id: perform-varying-alphanumeric-identifier
      *> rules: [2002-SR-14.8.27.2-2, 1985-SR-VI.6.21.3-4,
      *>    2014-SR-14.9.27.2-2, SR-14.9.28.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: perform-varying-alphanumeric-identifier-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFVAI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 X PIC X VALUE "1".
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM P1 VARYING X FROM 1 BY 1 UNTIL X = "9".
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
