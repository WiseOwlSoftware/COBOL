      *>--- conformance-case
      *> id: perform-varying-by-alphanumeric-85
      *> rules: [1985-SR-VI.6.21.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: perform-varying-alphanumeric-identifier-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.3 SR4: "Each identifier represents a numeric
      *> elementary item described in the Data Division." The item that
      *> is varied, N, is numeric; X, in the BY phrase, is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFVBA85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 X PIC X VALUE "1".
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM P1 VARYING N FROM 1 BY X UNTIL N = 2.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
