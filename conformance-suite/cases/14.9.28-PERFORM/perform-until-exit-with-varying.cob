      *>--- conformance-case
      *> id: perform-until-exit-with-varying
      *> rules: [SR-14.9.28.3-8]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: perform-until-exit-with-varying-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFUXV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 X PIC X VALUE "1".
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM VARYING N FROM 1 BY 1 UNTIL EXIT
           EXIT PERFORM END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
