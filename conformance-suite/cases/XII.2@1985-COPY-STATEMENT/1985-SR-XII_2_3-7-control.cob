      *>--- conformance-case
      *> id: 1985-SR-XII_2_3-7-control
      *> rules: [1985-SR-XII.2.3-7]
      *> accept: [85]
      *> files: [PDTEXT.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR7: "a COPY statement must not occur within a
      *> COPY statement." The program without the violation; the
      *> control of 1985-SR-XII_2_3-7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZEC.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PDTEXT REPLACING ==NOWHERE== BY ==PDTEXT==.
           STOP RUN.
