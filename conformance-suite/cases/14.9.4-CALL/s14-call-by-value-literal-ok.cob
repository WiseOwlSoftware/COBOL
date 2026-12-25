      *>--- conformance-case
      *> id: s14-call-by-value-literal-ok
      *> rules: [2002-SR-14.8.4.2-20, 2014-SR-14.9.4.2-23,
      *>    SR-14.9.4.3-23]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-call-by-value-literal:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VAL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14VALS-C" AS NESTED USING BY VALUE 5
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VALS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L-A.
       P1.
           IF L-A = 5 DISPLAY "FIVE" END-IF
           GOBACK.
       END PROGRAM S14VALS-C.
       END PROGRAM S14VAL-C.
