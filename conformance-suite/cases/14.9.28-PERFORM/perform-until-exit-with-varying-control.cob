      *>--- conformance-case
      *> id: perform-until-exit-with-varying-control
      *> rules: [SR-14.9.28.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of
      *> perform-until-exit-with-varying:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFUXV-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 X PIC X VALUE "1".
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 1
           EXIT PERFORM END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
