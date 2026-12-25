      *>--- conformance-case
      *> id: s14-call-nested-grandchild-ok
      *> rules: [2002-SR-14.8.4.2-13, 2014-SR-14.9.4.2-15,
      *>    SR-14.9.4.3-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-call-nested-grandchild:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NGRD-C.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14NGRDA-C" AS NESTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NGRDA-C.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NGRDG-C.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "G"
           GOBACK.
       END PROGRAM S14NGRDG-C.
       END PROGRAM S14NGRDA-C.
       END PROGRAM S14NGRD-C.
