      *>--- conformance-case
      *> id: s14-go-to-depending-noninteger-ok
      *> rules: [2002-SR-14.8.16.2-1, 2014-SR-14.9.16.2-1,
      *>    SR-14.9.17.3-1, 1985-SR-VI.6.15.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of s14-go-to-depending-noninteger:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GTNI-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SEL PIC 9V9 VALUE 2.
       01 NSEL PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           GO TO P1 P2 DEPENDING ON NSEL.
           DISPLAY "FELL".
           STOP RUN.
       P1.
           DISPLAY "P1".
           STOP RUN.
       P2.
           DISPLAY "P2".
           STOP RUN.
