      *>--- conformance-case
      *> id: numeric-test-group-with-signed-last-item-85-control
      *> rules: [1985-GR-VI.6.3.1.2-p5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of numeric-test-group-with-signed-last-item-85: no
      *> item of the group is signed, and the content is 1234.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NTGSGNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GS.
           05  S1 PIC XX VALUE "12".
           05  S2.
               10  S3 PIC 9 VALUE 3.
               10  S4 PIC 9 VALUE 4.
       PROCEDURE DIVISION.
       P1.
           IF GS IS NUMERIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
