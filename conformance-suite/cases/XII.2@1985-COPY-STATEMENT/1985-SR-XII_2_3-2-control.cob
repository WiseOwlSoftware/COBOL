      *>--- conformance-case
      *> id: 1985-SR-XII_2_3-2-control
      *> rules: [1985-SR-XII.2.3-2, 1985-GR-XII.2.4-2]
      *> accept: [85]
      *> files: [PDTEXT.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR2: "The COPY statement must be preceded by a
      *> space and terminated by the separator period." The program
      *> without the violation; the control of 1985-SR-XII_2_3-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZAC.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PDTEXT. DISPLAY "DONE".
           STOP RUN.
