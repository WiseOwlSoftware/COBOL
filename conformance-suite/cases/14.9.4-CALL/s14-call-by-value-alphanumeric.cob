      *>--- conformance-case
      *> id: s14-call-by-value-alphanumeric
      *> rules: [2002-SR-14.8.4.2-19, 2014-SR-14.9.4.2-22,
      *>    SR-14.9.4.3-22]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-call-by-value-alphanumeric-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR22: an identifier passed BY VALUE, or whose
      *> formal parameter is BY VALUE, is of class numeric, object or
      *> pointer. G is an alphanumeric group item. The conformance
      *> rules of group items (14.8.2.2) require nothing of an argument
      *> passed by value, so this rule alone is broken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 X PIC X(4) VALUE "0005".
          05 N PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "S14VAXS" AS NESTED USING BY VALUE G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VAXS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L-A.
       P1.
           IF L-A = 5 DISPLAY "FIVE" END-IF
           GOBACK.
       END PROGRAM S14VAXS.
       END PROGRAM S14VAX.
