      *>--- conformance-case
      *> id: 1985-GR-XII_2_4-12
      *> rules: [1985-GR-XII.2.4-12]
      *> files: [PB5126OU.cpy, PB5126IN.cpy]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the text of the COPY
      *>    statement and the library text decide it"}
      *> control: 1985-GR-XII_2_4-12-control
      *>---
      *> §1985:XII.2.4 GR12: "The text produced as a result of the
      *> complete processing of a COPY statement must not contain a COPY
      *> statement."
      *> The library text PB5126OU holds a COPY statement; PB5126IN,
      *> which the control copies, holds none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5126N1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START".
<<         COPY PB5126OU.
           DISPLAY "END".
           STOP RUN.
