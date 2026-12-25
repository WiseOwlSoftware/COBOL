      *>--- conformance-case
      *> id: 1985-SR-XII_2_3-2
      *> rules: [1985-SR-XII.2.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XII_2_3-2-control
      *> files: [PDTEXT.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR2: "The COPY statement must be preceded by a
      *> space and terminated by the separator period." No separator
      *> period follows the text-name; the period of the line ends the
      *> DISPLAY statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZAF.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY PDTEXT DISPLAY "DONE".
           STOP RUN.
