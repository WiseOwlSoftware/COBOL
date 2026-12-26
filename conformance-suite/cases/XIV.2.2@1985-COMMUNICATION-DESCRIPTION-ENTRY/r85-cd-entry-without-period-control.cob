      *>--- conformance-case
      *> id: r85-cd-entry-without-period-control
      *> rules: [1985-SR-XIV.2.1.1-p1, 1985-FMT-XIV.2.2.2]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of r85-cd-entry-without-period: the entry has its
      *> period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CDNC.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q.
       01  IN-1 PIC X(87).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
