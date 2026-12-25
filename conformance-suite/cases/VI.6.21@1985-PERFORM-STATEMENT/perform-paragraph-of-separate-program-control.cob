      *>--- conformance-case
      *> id: perform-paragraph-of-separate-program-control
      *> rules: [1985-GR-VI.6.21.4-13, 2002-SR-14.8.27.2-11,
      *>    2014-SR-14.9.27.2-11, SR-14.9.28.3-12]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of perform-paragraph-of-separate-program: the
      *> second program performs a paragraph of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFSEP1C.
       PROCEDURE DIVISION.
       MAIN-1.
           CALL "PFSEP2C".
           STOP RUN.
       P-OF-FIRST.
           DISPLAY "FIRST".
       END PROGRAM PFSEP1C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFSEP2C.
       PROCEDURE DIVISION.
       MAIN-2.
           PERFORM P-OF-SECOND.
           EXIT PROGRAM.
       P-OF-SECOND.
           DISPLAY "SECOND".
       END PROGRAM PFSEP2C.
