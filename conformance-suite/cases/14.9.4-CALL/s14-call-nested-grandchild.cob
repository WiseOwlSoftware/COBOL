      *>--- conformance-case
      *> id: s14-call-nested-grandchild
      *> rules: [2002-SR-14.8.4.2-13, 2014-SR-14.9.4.2-15,
      *>    SR-14.9.4.3-15]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-call-nested-grandchild-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR15: literal-1 of a NESTED CALL names a common
      *> program or one directly contained in the caller. The marked line
      *> names a program contained two levels down.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NGRD.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "S14NGRDG" AS NESTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NGRDA.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NGRDG.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "G"
           GOBACK.
       END PROGRAM S14NGRDG.
       END PROGRAM S14NGRDA.
       END PROGRAM S14NGRD.
