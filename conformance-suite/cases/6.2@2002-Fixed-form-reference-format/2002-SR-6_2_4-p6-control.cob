      *>--- conformance-case
      *> id: 2002-SR-6_2_4-p6-control
      *> rules: [2002-SR-6.2.4-p6]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-6_2_4-p6:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCONTK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WN PIC N(60).
       PROCEDURE DIVISION.
           MOVE N"ABC"-
           "LMN" TO WN.
           DISPLAY "ABCLMN".
           STOP RUN.
