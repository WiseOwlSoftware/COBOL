      *>--- conformance-case
      *> id: s14-call-value-to-reference-formal-ok
      *> rules: [2002-SR-14.8.4.2-18, 2014-SR-14.9.4.2-21,
      *>    SR-14.9.4.3-21, SR-14.9.4.3-19]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-call-value-to-reference-formal:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14MVR-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14MVRS-C" AS NESTED USING BY CONTENT W-A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14MVRS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       PROCEDURE DIVISION USING L-A.
       P1.
           IF L-A = 5 DISPLAY "FIVE" END-IF
           GOBACK.
       END PROGRAM S14MVRS-C.
       END PROGRAM S14MVR-C.
