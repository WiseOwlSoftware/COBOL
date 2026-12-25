      *>--- conformance-case
      *> id: perform-varying-from-a-group-control
      *> rules: [1985-SR-VI.6.21.3-4, 2002-SR-14.8.27.2-2,
      *>    2014-SR-14.9.27.2-2, SR-14.9.28.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of perform-varying-from-a-group: the identifier of
      *> the FROM phrase is the numeric item G1 of the group. N is 1 and
      *> 2 in the range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFVGRPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  G.
           05  G1 PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1 VARYING N FROM G1 BY 1 UNTIL N > 2.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
