      *>--- conformance-case
      *> id: s14-call-reference-to-value-formal-ok
      *> rules: [2002-SR-14.8.4.2-16, 2014-SR-14.9.4.2-19,
      *>    SR-14.9.4.3-19, FMT-14.9.4.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-call-reference-to-value-formal:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14MRV-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14MRVS-C" AS NESTED USING BY REFERENCE W-A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14MRVS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE L-A.
       P1.
           IF L-A = 5 DISPLAY "FIVE" END-IF
           GOBACK.
       END PROGRAM S14MRVS-C.
       END PROGRAM S14MRV-C.
