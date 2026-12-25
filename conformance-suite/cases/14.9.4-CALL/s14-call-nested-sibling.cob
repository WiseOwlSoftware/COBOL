      *>--- conformance-case
      *> id: s14-call-nested-sibling
      *> rules: [2002-SR-14.8.4.2-13, 2014-SR-14.9.4.2-15,
      *>    SR-14.9.4.3-15]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-call-nested-sibling-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR15: literal-1 of a NESTED CALL names a common
      *> program or one directly contained in the caller. The marked line
      *> names a sibling that is neither.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NSIB.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14NSIBA" AS NESTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NSIBA.
       PROCEDURE DIVISION.
       P1.
<<         CALL "S14NSIBB" AS NESTED
           GOBACK.
       END PROGRAM S14NSIBA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NSIBB.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "B"
           GOBACK.
       END PROGRAM S14NSIBB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NSIBD COMMON.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "D"
           GOBACK.
       END PROGRAM S14NSIBD.
       END PROGRAM S14NSIB.
