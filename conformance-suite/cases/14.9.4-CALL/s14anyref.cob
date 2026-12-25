      *>--- conformance-case
      *> id: s14anyref
      *> rules: [2002-SR-14.8.4.2-10, 2014-SR-14.9.4.2-11,
      *>    SR-14.9.4.3-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14anyref-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR11: identifier-2 is not described with ANY
      *> LENGTH. L on the marked line is, and it is the second argument:
      *> W before it complies. Fails if only the first argument is
      *> checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
       MAIN.
           CALL "S14ANYREFI" AS NESTED USING X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYREFI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(6).
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
       MAIN.
           MOVE L TO W
<<         CALL "S14ANYREFL" USING BY REFERENCE W L
           DISPLAY W
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYREFL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 M PIC X(6).
       01 N PIC X(6).
       PROCEDURE DIVISION USING M N.
       MAIN.
           CONTINUE
           GOBACK.
       END PROGRAM S14ANYREFL.
       END PROGRAM S14ANYREFI.
       END PROGRAM S14ANYREF.
