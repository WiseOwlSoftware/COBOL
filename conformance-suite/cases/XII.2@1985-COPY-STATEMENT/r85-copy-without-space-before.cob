      *>--- conformance-case
      *> id: r85-copy-without-space-before
      *> rules: [1985-SR-XII.2.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-copy-without-space-before-control
      *> files: [R85SPC.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR2: "The COPY statement must be preceded by a
      *> space and terminated by the separator period." A right
      *> parenthesis, a separator that needs no space after it, stands
      *> directly before the word COPY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZBF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-T VALUE "AB".
           05  W-E PIC X OCCURS 2 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY W-E (2)COPY R85SPC.
           STOP RUN.
