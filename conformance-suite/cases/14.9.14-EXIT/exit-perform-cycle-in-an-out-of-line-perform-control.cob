      *>--- conformance-case
      *> id: exit-perform-cycle-in-an-out-of-line-perform-control
      *> rules: [2002-SR-14.8.13.2-10, 2014-SR-14.9.13.2-10,
      *>    SR-14.9.14.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> exit-perform-cycle-in-an-out-of-line-perform:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EPCOOLK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1 1 TIMES.
           STOP RUN.
       P1.
           PERFORM 2 TIMES
               DISPLAY "A"
               EXIT PERFORM CYCLE
           END-PERFORM.
