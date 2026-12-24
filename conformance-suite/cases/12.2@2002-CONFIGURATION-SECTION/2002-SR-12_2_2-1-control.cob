      *>--- conformance-case
      *> id: 2002-SR-12_2_2-1-control
      *> rules: [2002-SR-12.2.2-1, 2014-SR-12.3.2-1, SR-12.3.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-12_2_2-1:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERK.
       PROCEDURE DIVISION.
           CALL "INNERK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERK.
       PROCEDURE DIVISION.
           DISPLAY "INNERK"
           EXIT PROGRAM.
       END PROGRAM INNERK.
       END PROGRAM OUTERK.
