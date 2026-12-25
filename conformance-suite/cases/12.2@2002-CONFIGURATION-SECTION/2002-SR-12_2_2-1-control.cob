      *>--- conformance-case
      *> id: 2002-SR-12_2_2-1-control
      *> rules: [2002-SR-12.2.2-1, 2014-SR-12.3.2-1, SR-12.3.3-1,
      *>    1985-SR-VI.4.2-p3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-12_2_2-1:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INNERK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "INNERK"
           EXIT PROGRAM.
       END PROGRAM INNERK.
       END PROGRAM OUTERK.
