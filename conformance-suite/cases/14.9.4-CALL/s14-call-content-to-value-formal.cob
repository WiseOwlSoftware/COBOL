      *>--- conformance-case
      *> id: s14-call-content-to-value-formal
      *> rules: [2002-SR-14.8.4.2-16, 2014-SR-14.9.4.2-19,
      *>    SR-14.9.4.3-19]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-call-content-to-value-formal-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR19: an argument passed BY CONTENT takes a BY
      *> REFERENCE formal; the formal of the marked CALL is BY VALUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14MCV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "S14MCVS" AS NESTED USING BY CONTENT W-A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14MCVS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L-A.
       P1.
           IF L-A = 5 DISPLAY "FIVE" END-IF
           GOBACK.
       END PROGRAM S14MCVS.
       END PROGRAM S14MCV.
