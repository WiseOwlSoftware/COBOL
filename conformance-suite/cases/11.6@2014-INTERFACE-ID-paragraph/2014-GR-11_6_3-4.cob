      *>--- conformance-case
      *> id: 2014-GR-11_6_3-4
      *> rules: [2014-GR-11.6.3-4, 2002-GR-11.5.3-4, GR-11.6.4-4]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the general rule
      *>    is a requirement on the source text: the parameter-name is
      *>    described in it"}
      *> control: 2014-GR-11_6_3-4-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2014:11.6.3 GR4 (INTERFACE-ID paragraph). A refusal: the rule
      *> forbids the marked line of the program below; a compiler that
      *> accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1634 USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       PROCEDURE DIVISION.
       METHOD-ID. PUT-IT.
       DATA DIVISION.
       LINKAGE SECTION.
<<     01 T PIC X.
       PROCEDURE DIVISION USING T.
       END METHOD PUT-IT.
       END INTERFACE I1634.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR1634M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM GR1634M.
