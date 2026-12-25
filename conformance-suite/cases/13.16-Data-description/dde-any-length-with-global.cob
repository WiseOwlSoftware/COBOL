      *>--- conformance-case
      *> id: dde-any-length-with-global
      *> rules: [2002-SR-13.14.2-16, 2014-SR-13.16.2-17, SR-13.16.3-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: dde-any-length-with-global-ok
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR17 (§2002:13.14.2 SR16): with the ANY LENGTH clause
      *> the only other clauses permitted are those listed; GLOBAL is not one.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEALG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           CALL "DDEALGS" USING W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEALGS.
       DATA DIVISION.
       LINKAGE SECTION.
<<     01  L PIC X ANY LENGTH IS GLOBAL.
       PROCEDURE DIVISION USING L.
           DISPLAY L
           GOBACK.
       END PROGRAM DDEALGS.
       END PROGRAM DDEALG.
