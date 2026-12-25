      *>--- conformance-case
      *> id: s14-call-nested-in-function
      *> rules: [2002-SR-14.8.4.2-12, 2014-SR-14.9.4.2-13,
      *>    SR-14.9.4.3-13]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-call-nested-in-function-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR13: NESTED is written in a program definition
      *> only; the marked line stands in a function definition. A NESTED
      *> CALL there can name no contained or common program either.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S14NFNF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       P1.
<<         CALL "S14NFNS" AS NESTED
           MOVE "F" TO R
           GOBACK.
       END FUNCTION S14NFNF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NFNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION S14NFNF.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION S14NFNF = "F" DISPLAY "F" END-IF
           STOP RUN.
       END PROGRAM S14NFNM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NFNS.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "SUB"
           GOBACK.
       END PROGRAM S14NFNS.
