      *>--- conformance-case
      *> id: s14-call-by-reference-object-ok
      *> rules: [2002-SR-14.8.4.2-11, 2014-SR-14.9.4.2-10,
      *>    SR-14.9.4.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-call-by-reference-object:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OREF-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE BASE.
       PROCEDURE DIVISION.
       MAIN.
           SET O TO NULL
           CALL "S14OREFS-C" USING BY CONTENT O
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OREFS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE BASE.
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14OREFS-C.
       END PROGRAM S14OREF-C.
