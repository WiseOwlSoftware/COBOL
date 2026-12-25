      *>--- conformance-case
      *> id: configuration-section-in-an-indirectly-contained-program-control
      *> rules: [2002-SR-12.2.2-1, 2014-SR-12.3.2-1, SR-12.3.3-1,
      *>    1985-SR-VI.4.2-p3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> configuration-section-in-an-indirectly-contained-program: the
      *> same program without the Configuration Section in INDIR3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INDIR1C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INDIR2"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INDIR2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INDIR3".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INDIR3.
       ENVIRONMENT DIVISION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "THIRD PROGRAM".
       END PROGRAM INDIR3.
       END PROGRAM INDIR2.
       END PROGRAM INDIR1C.
