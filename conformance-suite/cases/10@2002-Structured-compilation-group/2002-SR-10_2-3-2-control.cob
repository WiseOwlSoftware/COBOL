      *>--- conformance-case
      *> id: 2002-SR-10_2-3-2-control
      *> rules: [2002-SR-10.2-3, 2014-SR-10.3-3, 2002-SR-10.2-4,
      *>    2014-SR-10.3-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-10_2-3-2: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDPD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       PROCEDURE DIVISION.
           DISPLAY "ORDER OK"
           STOP RUN.
       END PROGRAM ORDPD.
