      *>--- conformance-case
      *> id: perform-until-exit-two-levels-under-varying-control
      *> rules: [SR-14.9.28.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of perform-until-exit-two-levels-under-varying:
      *> the same program with a condition in place of EXIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFUXD-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 2
               PERFORM 1 TIMES
                   PERFORM UNTIL N > 8
                       DISPLAY "P"
                       EXIT PERFORM
                   END-PERFORM
               END-PERFORM
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
