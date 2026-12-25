      *>--- conformance-case
      *> id: pb5073-global-data-name-duplicated-control
      *> rules: [SR-13.18.27.3-1, 2014-SR-8.4.1-p3, SR-8.4.2.1-p3,
      *>    1985-SR-IV.4.3.8.1-p2]
      *> accept: [85, 2014, 2023]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb5073-global-data-name-duplicated:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5073N-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DUP-NAME PIC X VALUE "A" GLOBAL.
       01  GRP.
               02  DUP-2 PIC X.
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "OK"
           STOP RUN.
