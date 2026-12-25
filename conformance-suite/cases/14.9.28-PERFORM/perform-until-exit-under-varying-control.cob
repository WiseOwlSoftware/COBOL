      *>--- conformance-case
      *> id: perform-until-exit-under-varying-control
      *> rules: [SR-14.9.28.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of
      *> perform-until-exit-under-varying:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFUXU-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 1
               ADD 1 TO N
               PERFORM UNTIL N > 8
                   EXIT PERFORM
               END-PERFORM
           END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
