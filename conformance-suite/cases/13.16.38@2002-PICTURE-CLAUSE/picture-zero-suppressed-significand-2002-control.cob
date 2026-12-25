      *>--- conformance-case
      *> id: picture-zero-suppressed-significand-2002-control
      *> rules: [2002-GR-13.16.38.3-12]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of picture-zero-suppressed-significand-2002: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICZSIGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 999E+99.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
