      *>--- conformance-case
      *> id: s14-call-by-value-alphanumeric-ok
      *> rules: [2002-SR-14.8.4.2-19, 2014-SR-14.9.4.2-22,
      *>    SR-14.9.4.3-22]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-call-by-value-alphanumeric:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VAX-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 X PIC X(4) VALUE "0005".
          05 N PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14VAXS-C" AS NESTED USING BY VALUE N
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VAXS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L-A.
       P1.
           IF L-A = 5 DISPLAY "FIVE" END-IF
           GOBACK.
       END PROGRAM S14VAXS-C.
       END PROGRAM S14VAX-C.
