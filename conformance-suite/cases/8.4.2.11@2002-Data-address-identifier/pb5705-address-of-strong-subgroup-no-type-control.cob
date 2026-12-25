      *>--- conformance-case
      *> id: pb5705-address-of-strong-subgroup-no-type-control
      *> rules: [2002-SR-8.4.2.11.2-4, 2014-SR-8.4.2.11.2-5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb5705-address-of-strong-subgroup-no-type:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5705B-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-REC IS TYPEDEF STRONG.
           05 T-X PIC X(2).
           05 T-G.
              10 T-A PIC X(4).
       01  S TYPE T-REC.
       PROCEDURE DIVISION.
           IF ADDRESS OF S NOT = NULL DISPLAY "ADDR-TAKEN".
           STOP RUN.
