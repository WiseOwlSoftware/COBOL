      *>--- conformance-case
      *> id: s14-go-to-not-last-ok
      *> rules: [2002-SR-14.8.16.2-2, 2014-SR-14.9.16.2-2,
      *>    SR-14.9.17.3-2, 1985-SR-VI.6.15.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of s14-go-to-not-last:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GTNL-C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "S" DISPLAY "T" GO TO PARA-A.
       PARA-A.
           DISPLAY "A".
           STOP RUN.
