      *>--- conformance-case
      *> id: s14-call-by-reference-strong-ok
      *> rules: [2002-SR-14.8.4.2-11, 2014-SR-14.9.4.2-10,
      *>    SR-14.9.4.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-call-by-reference-strong:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14STRG-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T IS TYPEDEF STRONG.
          05 F1 PIC 9(4).
       01 V TYPE T.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 12 TO F1 OF V
           CALL "S14STRGS-C" USING BY CONTENT V
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14STRGS-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T IS TYPEDEF STRONG.
          05 F1 PIC 9(4).
       LINKAGE SECTION.
       01 L TYPE T.
       PROCEDURE DIVISION USING L.
       P1.
           IF F1 OF L = 12 DISPLAY "CALLED" END-IF
           GOBACK.
       END PROGRAM S14STRGS-C.
       END PROGRAM S14STRG-C.
