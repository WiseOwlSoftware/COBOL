      *>--- conformance-case
      *> id: 1985-GR-XII_2_4-12-control
      *> rules: [1985-GR-XII.2.4-12]
      *> accept: [85]
      *> files: [PB5126OU.cpy, PB5126IN.cpy]
      *> source-format: fixed
      *>---
      *> The control of 1985-GR-XII_2_4-12: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5126N1C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START".
           COPY PB5126IN.
           DISPLAY "END".
           STOP RUN.
