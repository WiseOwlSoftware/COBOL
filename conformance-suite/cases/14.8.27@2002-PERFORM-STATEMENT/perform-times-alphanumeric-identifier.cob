      *>--- conformance-case
      *> id: perform-times-alphanumeric-identifier
      *> rules: [1985-SR-VI.6.21.3-4, 2002-SR-14.8.27.2-2,
      *>    2014-SR-14.9.27.2-2, SR-14.9.28.3-2, 2002-SR-5.4-2,
      *>    2014-SR-5.5-2, SR-5.5-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: perform-times-noninteger-identifier-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.27.2 SR2: "Each identifier shall reference a numeric
      *> elementary item described in the data division." X, the
      *> identifier of the TIMES phrase, is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFTAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 X PIC X VALUE "1".
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM P1 X TIMES.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
