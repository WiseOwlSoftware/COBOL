      *>--- conformance-case
      *> id: 1985-SR-XII_2_3-7
      *> rules: [1985-SR-XII.2.3-7]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XII_2_3-7-control
      *> files: [PDTEXT.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR7: "a COPY statement must not occur within a
      *> COPY statement." Pseudo-text-2 holds a COPY statement. NOWHERE
      *> is no word of the library text, so nothing is replaced and the
      *> library text is that of the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZEF.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY PDTEXT REPLACING ==NOWHERE== BY ==COPY PDTEXT.==.
           STOP RUN.
