      *>--- conformance-case
      *> id: r85-perform-procedure-name-with-end-perform-control
      *> rules: [1985-SR-VI.6.21.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-perform-procedure-name-with-end-perform: one
      *> PERFORM statement with the imperative statement and END-PERFORM
      *> and no procedure-name, and one with the procedure-name alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85PDC.
       PROCEDURE DIVISION.
       M.
           PERFORM 2 TIMES DISPLAY "IN LINE" END-PERFORM.
           PERFORM P1 2 TIMES.
           STOP RUN.
       P1.
           DISPLAY "P1".
