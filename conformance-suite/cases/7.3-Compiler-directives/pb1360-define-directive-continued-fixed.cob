      *>--- conformance-case
      *> id: pb1360-define-directive-continued-fixed
      *> rules: [SR-7.3.3-1, 2014-SR-7.3.2-1, 2002-SR-7.2.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1360-define-directive-continued-fixed-control
      *> source-format: fixed
      *>---
      *> §2023:7.3.3 SR1: "A compiler directive shall be specified on
      *> one line, except for the EVALUATE and the IF directives". The
      *> marked line continues one.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFLINE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FIRST"
       >>DEFINE XX AS "AB"
<<    -    "CD"
       >>IF XX = "ABCD"
           DISPLAY "SECOND"
       >>END-IF
           STOP RUN.
