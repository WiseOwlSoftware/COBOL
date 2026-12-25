      *>--- conformance-case
      *> id: s14-call-nested-outermost-ok
      *> rules: [2002-SR-14.8.4.2-13, 2014-SR-14.9.4.2-15,
      *>    SR-14.9.4.3-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-call-nested-outermost:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NOM-C.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14NOO-C"
           STOP RUN.
       END PROGRAM S14NOM-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NOO-C.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "O"
           GOBACK.
       END PROGRAM S14NOO-C.
