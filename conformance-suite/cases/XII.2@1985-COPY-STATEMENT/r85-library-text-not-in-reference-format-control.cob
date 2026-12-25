      *>--- conformance-case
      *> id: r85-library-text-not-in-reference-format-control
      *> rules: [1985-GR-XII.2.4-9]
      *> accept: [85]
      *> files: [R85LGOOD.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.4 GR9: "Library text must conform to the rules for
      *> COBOL reference format." The program without the violation;
      *> the control of r85-library-text-not-in-reference-format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZJC.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY R85LGOOD.
           STOP RUN.
