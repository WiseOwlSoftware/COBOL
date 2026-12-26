      *>--- conformance-case
      *> id: perform-until-exit-out-of-line-under-varying-control
      *> rules: [SR-14.9.28.3-8, GR-14.9.28.4-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of perform-until-exit-out-of-line-under-varying:
      *> the same program with a condition in place of EXIT. P1 runs
      *> until K is 2: twice in the first iteration, not at all in the
      *> second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFUXO-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 2
               PERFORM P1 UNTIL K = 2
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
       P1.
           DISPLAY "P"
           ADD 1 TO K
           IF K = 3
               STOP RUN
           END-IF.
