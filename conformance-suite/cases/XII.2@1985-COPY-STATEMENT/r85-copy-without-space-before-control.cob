      *>--- conformance-case
      *> id: r85-copy-without-space-before-control
      *> rules: [1985-SR-XII.2.3-2]
      *> accept: [85]
      *> files: [R85SPC.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR2: "The COPY statement must be preceded by a
      *> space and terminated by the separator period." The program
      *> without the violation; the control of
      *> r85-copy-without-space-before.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-T VALUE "AB".
           05  W-E PIC X OCCURS 2 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-E (2) COPY R85SPC.
           STOP RUN.
