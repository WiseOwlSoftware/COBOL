      *>--- conformance-case
      *> id: data-division-sections-out-of-order-85-control
      *> rules: [1985-FMT-IV.6.3.2.2.1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of data-division-sections-out-of-order-85: the
      *> WORKING-STORAGE SECTION comes before the LINKAGE SECTION.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDORDC.
       DATA DIVISION.
<<     WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A".
       LINKAGE SECTION.
       01  B PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A.
           STOP RUN.
