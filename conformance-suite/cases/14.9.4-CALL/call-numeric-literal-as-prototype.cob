      *>--- conformance-case
      *> id: call-numeric-literal-as-prototype
      *> rules: [2002-SR-14.8.4.2-2, 2014-SR-14.9.4.2-2,
      *>    SR-14.9.4.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: call-literal-as-prototype-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR2 (§2014:14.9.4.2 SR2, §2002:14.8.4.2 SR2),
      *> under the heading of every format: "Literal-1 shall be an
      *> alphanumeric or national literal". The literal on the marked
      *> line is numeric and stands before AS and a
      *> program-prototype-name. The control writes the name of the
      *> program in quotation marks. Fails if a compiler checks
      *> literal-1 only in a CALL without AS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LIAS IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM P3LIAS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LIA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P3LIAS.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL 123 AS P3LIAS
           DISPLAY "RETURNED"
           STOP RUN.
       END PROGRAM P3LIA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LIAS.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM P3LIAS.
