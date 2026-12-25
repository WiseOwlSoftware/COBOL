      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-11
      *> rules: [2002-SR-14.8.4.2-10, 2014-SR-14.9.4.2-11,
      *>    SR-14.9.4.3-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_4_2-11-ok
      *> source-format: fixed
      *>---
      *> §2014:14.9.4.2 SR11, §2023:14.9.4.3 SR11: "Identifier-2 and
      *> identifier-3 shall not be described with the ANY LENGTH
      *> clause." (§2002:14.8.4.2 SR10 the same, with identifier-4.) L
      *> on the marked line is, and is passed by content. Fails if only
      *> an argument passed by reference is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
           CALL "S11I" AS NESTED USING W
           DISPLAY W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC X(3).
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
           MOVE L TO F
<<         CALL "S11X" USING BY CONTENT L
           GOBACK.
       END PROGRAM S11I.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11X COMMON.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
           DISPLAY L
           GOBACK.
       END PROGRAM S11X.
       END PROGRAM S11M.
