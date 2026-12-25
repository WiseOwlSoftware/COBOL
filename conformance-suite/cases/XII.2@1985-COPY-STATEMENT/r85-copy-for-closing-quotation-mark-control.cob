      *>--- conformance-case
      *> id: r85-copy-for-closing-quotation-mark-control
      *> rules: [1985-SR-XII.2.3-7]
      *> accept: [85]
      *> files: [R85PERI.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR7: "A COPY statement may be specified in the
      *> source program anywhere a character-string or a separator,
      *> other than the closing quotation mark, may occur". The program
      *> without the violation; the control of
      *> r85-copy-for-closing-quotation-mark.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85D7C.
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY "A" COPY R85PERI.
           STOP RUN.
