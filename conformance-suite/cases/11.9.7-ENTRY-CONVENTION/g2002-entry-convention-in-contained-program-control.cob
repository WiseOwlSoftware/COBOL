      *>--- conformance-case
      *> id: g2002-entry-convention-in-contained-program-control
      *> rules: [SR-11.9.7.3-1, 2014-SR-11.9.6.2-1, 2002-SR-11.8.5.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-entry-convention-in-contained-program:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERBK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INNERDK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERDK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "INNERDK"
           GOBACK.
       END PROGRAM INNERDK.
       END PROGRAM OUTERBK.
