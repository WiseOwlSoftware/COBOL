      *>--- conformance-case
      *> id: s14-call-nested-in-function-ok
      *> rules: [2002-SR-14.8.4.2-12, 2014-SR-14.9.4.2-13,
      *>    SR-14.9.4.3-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-call-nested-in-function:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S14NFNF-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       P1.
           CALL "S14NFNS-C"
           MOVE "F" TO R
           GOBACK.
       END FUNCTION S14NFNF-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NFNM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION S14NFNF-C.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION S14NFNF-C = "F" DISPLAY "F" END-IF
           STOP RUN.
       END PROGRAM S14NFNM-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NFNS-C.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "SUB"
           GOBACK.
       END PROGRAM S14NFNS-C.
