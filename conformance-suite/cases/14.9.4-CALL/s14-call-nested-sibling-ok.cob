      *>--- conformance-case
      *> id: s14-call-nested-sibling-ok
      *> rules: [2002-SR-14.8.4.2-13, 2014-SR-14.9.4.2-15,
      *>    SR-14.9.4.3-15, 2002-GR-14.8.4.3-6, GR-14.9.4.4-6, 2002-FMT-10.5.1,
      *>    2014-FMT-10.6.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-call-nested-sibling:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NSIB-C.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14NSIBA-C" AS NESTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NSIBA-C.
       PROCEDURE DIVISION.
       P1.
           CALL "S14NSIBD-C" AS NESTED
           GOBACK.
       END PROGRAM S14NSIBA-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NSIBB-C.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "B"
           GOBACK.
       END PROGRAM S14NSIBB-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NSIBD-C COMMON.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "D"
           GOBACK.
       END PROGRAM S14NSIBD-C.
       END PROGRAM S14NSIB-C.
