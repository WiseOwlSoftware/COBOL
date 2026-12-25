      *>--- conformance-case
      *> id: s14-content-argument-pointer-category
      *> rules: [2002-SR-14.7.1.2.2-p2, 2014-SR-14.8.1.2.2-p2,
      *>    SR-14.8.2.3.3-p2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-content-argument-pointer-category-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.3: for a pointer formal the rules are those of a
      *> SET from the argument. A data-pointer is no sender of a SET into
      *> a program-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CAPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE POINTER.
       01 B USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "S14CAPCS" AS NESTED USING BY CONTENT A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CAPCS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14CAPCS.
       END PROGRAM S14CAPC.
