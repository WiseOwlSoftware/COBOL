      *>--- conformance-case
      *> id: s14-go-to-not-last
      *> rules: [2002-SR-14.8.16.2-2, 2014-SR-14.9.16.2-2,
      *>    SR-14.9.17.3-2, 1985-SR-VI.6.15.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: s14-go-to-not-last-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.17.3 SR2: a format 1 GO TO in a sequence of
      *> imperative statements is the last of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GTNL.
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY "S" GO TO PARA-A DISPLAY "T".
       PARA-A.
           DISPLAY "A".
           STOP RUN.
