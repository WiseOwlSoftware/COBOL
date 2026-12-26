      *>--- conformance-case
      *> id: pb6010-cd-record-global-85-control
      *> rules: [1985-SR-X.4.6.3-1]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of pb6010-cd-record-global-85: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6010CDC.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           MESSAGE COUNT IS IN-COUNT.
       01  CDIN-REC PIC X(87).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
