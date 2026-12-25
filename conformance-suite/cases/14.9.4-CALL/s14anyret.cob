      *>--- conformance-case
      *> id: s14anyret
      *> rules: [2002-SR-14.8.4.2-10, 2014-SR-14.9.4.2-11,
      *>    SR-14.9.4.3-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14anyret-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR11: identifier-3 is not described with ANY
      *> LENGTH. L on the marked line is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYRET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
       MAIN.
           CALL "S14ANYRETI" AS NESTED USING X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYRETI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(6).
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
       MAIN.
           MOVE L TO W
<<         CALL "S14ANYRETL" RETURNING L
           DISPLAY W
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYRETL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 M PIC X(6).
       PROCEDURE DIVISION RETURNING M.
       MAIN.
           MOVE "ABCDEF" TO M
           GOBACK.
       END PROGRAM S14ANYRETL.
       END PROGRAM S14ANYRETI.
       END PROGRAM S14ANYRET.
