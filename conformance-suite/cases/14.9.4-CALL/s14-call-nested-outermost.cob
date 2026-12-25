      *>--- conformance-case
      *> id: s14-call-nested-outermost
      *> rules: [2002-SR-14.8.4.2-13, 2014-SR-14.9.4.2-15,
      *>    SR-14.9.4.3-15]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-call-nested-outermost-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR15: with NESTED, literal-1 names a common
      *> program or a program directly contained in the calling program.
      *> S14NOO is a separately compiled outermost program of the group:
      *> its name is in scope (8.4.6.3 rule 3) and it is neither.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NOM.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "S14NOO" AS NESTED
           STOP RUN.
       END PROGRAM S14NOM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NOO.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "O"
           GOBACK.
       END PROGRAM S14NOO.
