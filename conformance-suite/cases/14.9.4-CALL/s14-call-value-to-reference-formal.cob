      *>--- conformance-case
      *> id: s14-call-value-to-reference-formal
      *> rules: [2002-SR-14.8.4.2-18, 2014-SR-14.9.4.2-21,
      *>    SR-14.9.4.3-21]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-call-value-to-reference-formal-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR21: an argument passed BY VALUE takes a BY VALUE
      *> formal; the formal of the marked CALL is BY REFERENCE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14MVR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "S14MVRS" AS NESTED USING BY VALUE W-A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14MVRS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       PROCEDURE DIVISION USING L-A.
       P1.
           IF L-A = 5 DISPLAY "FIVE" END-IF
           GOBACK.
       END PROGRAM S14MVRS.
       END PROGRAM S14MVR.
