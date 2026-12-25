      *>--- conformance-case
      *> id: s14-call-prototype-not-in-repository-ok
      *> rules: [2002-SR-14.8.4.2-14, 2014-SR-14.9.4.2-16,
      *>    SR-14.9.4.3-16]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-call-prototype-not-in-repository:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PROT-C IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM S14PROT-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PROTM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM S14PROT-C.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14PROT-C" AS S14PROT-C
           STOP RUN.
       END PROGRAM S14PROTM-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PROT-C.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14PROT-C.
