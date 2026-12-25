      *>--- conformance-case
      *> id: identification-division-without-program-id-85-control
      *> rules: [1985-SR-IV.6.1.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of identification-division-without-program-id-85:
      *> the PROGRAM-ID paragraph is there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HASNAME.
<<     DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A.
           STOP RUN.
