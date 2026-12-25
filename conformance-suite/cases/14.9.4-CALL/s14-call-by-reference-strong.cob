      *>--- conformance-case
      *> id: s14-call-by-reference-strong
      *> rules: [2002-SR-14.8.4.2-11, 2014-SR-14.9.4.2-10,
      *>    SR-14.9.4.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-call-by-reference-strong-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR10: an identifier-2 passed BY REFERENCE is not a
      *> strongly-typed group item. V on the marked line is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14STRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T IS TYPEDEF STRONG.
          05 F1 PIC 9(4).
       01 V TYPE T.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 12 TO F1 OF V
<<         CALL "S14STRGS" USING BY REFERENCE V
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14STRGS.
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
       END PROGRAM S14STRGS.
       END PROGRAM S14STRG.
