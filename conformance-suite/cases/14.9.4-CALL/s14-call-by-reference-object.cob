      *>--- conformance-case
      *> id: s14-call-by-reference-object
      *> rules: [2002-SR-14.8.4.2-11, 2014-SR-14.9.4.2-10,
      *>    SR-14.9.4.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-call-by-reference-object-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR10: an identifier-2 passed BY REFERENCE is not
      *> of class object. O on the marked line is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OREF.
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
<<         CALL "S14OREFS" USING BY REFERENCE O
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OREFS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE BASE.
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14OREFS.
       END PROGRAM S14OREF.
