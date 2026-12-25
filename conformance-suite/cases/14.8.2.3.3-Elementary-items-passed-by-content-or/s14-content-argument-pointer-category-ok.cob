      *>--- conformance-case
      *> id: s14-content-argument-pointer-category-ok
      *> rules: [2002-SR-14.7.1.2.2-p2, 2014-SR-14.8.1.2.2-p2,
      *>    SR-14.8.2.3.3-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-content-argument-pointer-category:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CAPC-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE POINTER.
       01 B USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14CAPCS-C" AS NESTED USING BY CONTENT B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CAPCS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14CAPCS-C.
       END PROGRAM S14CAPC-C.
