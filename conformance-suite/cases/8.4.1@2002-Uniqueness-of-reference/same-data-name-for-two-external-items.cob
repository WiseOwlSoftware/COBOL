      *>--- conformance-case
      *> id: same-data-name-for-two-external-items
      *> rules: [2002-SR-8.4.1.1-p3, 2014-SR-8.4.1-p3, SR-8.4.2.1-p3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: same-data-name-for-two-external-items-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTDUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A PIC X EXTERNAL.
       01 GRP-B EXTERNAL.
<<        05 REC-A PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
