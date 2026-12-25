      *>--- conformance-case
      *> id: same-data-name-for-two-external-items-control
      *> rules: [2002-SR-8.4.1.1-p3, 2014-SR-8.4.1-p3, SR-8.4.2.1-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> same-data-name-for-two-external-items:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTDUP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A PIC X EXTERNAL.
       01 GRP-B EXTERNAL.
          05 REC-B PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
