      *>--- conformance-case
      *> id: pb5290-cd-later-record-condition-value-control
      *> rules: [1985-SR-XIV.2.2.3-9, 2002-SR-A.1.2.2-9]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb5290-cd-later-record-condition-value:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5290N2C.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CO FOR OUTPUT
           STATUS KEY IS CO-ST.
       01  R1.
           02 R1-A PIC X(8).
           02 R1-ST PIC XX.
              88 R1-OK VALUE "00".
           02 R1-B PIC X(13).
       01  R2.
           02 R2-A PIC X(8).
           02 R2-ST PIC XX.
           02 R2-B PIC X(13).
       PROCEDURE DIVISION.
       P1.
           MOVE "00" TO CO-ST.
           DISPLAY CO-ST.
           STOP RUN.
