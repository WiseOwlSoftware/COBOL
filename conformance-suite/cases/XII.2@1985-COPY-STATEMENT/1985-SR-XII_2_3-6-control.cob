      *>--- conformance-case
      *> id: 1985-SR-XII_2_3-6-control
      *> rules: [1985-SR-XII.2.3-6, 2002-SR-7.1.2.2-10,
      *>    2014-SR-7.2.2.2-10, 2014-GR-7.2.1.2-p2]
      *> accept: [85, 2002, 2014]
      *> files: [PB5085LB.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR6: "Word-1 or word-2 may be any single COBOL
      *> word except 'COPY'." The program without the violation; the
      *> control of 1985-SR-XII_2_3-6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZDC.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY PB5085LB REPLACING ZZQ BY DISPLAY.
           STOP RUN.
