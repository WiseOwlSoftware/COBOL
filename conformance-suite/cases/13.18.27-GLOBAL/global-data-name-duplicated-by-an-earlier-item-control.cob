      *>--- conformance-case
      *> id: global-data-name-duplicated-by-an-earlier-item-control
      *> rules: [1985-SR-X.4.6.3-2, 1985-SR-IV.4.3.8.1-p2,
      *>    2014-SR-8.4.1-p3, SR-8.4.2.1-p3, SR-13.18.27.3-1]
      *> accept: [85, 2014, 2023]
      *> source-format: fixed
      *>---
      *> The control of global-data-name-duplicated-by-an-earlier-item:
      *> the two items have different names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18GLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           02  DUP-2 PIC X.
       01  DUP-NAME PIC X VALUE "A" GLOBAL.
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "OK".
           STOP RUN.
