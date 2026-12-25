      *>--- conformance-case
      *> id: s14-call-prototype-not-in-repository
      *> rules: [2002-SR-14.8.4.2-14, 2014-SR-14.9.4.2-16,
      *>    SR-14.9.4.3-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-call-prototype-not-in-repository-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR16: program-prototype-name-1 is specified in a
      *> program-specifier of the REPOSITORY paragraph. The marked CALL
      *> names a prototype that no specifier names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PROT IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM S14PROT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PROTM.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "S14PROT" AS S14PROT
           STOP RUN.
       END PROGRAM S14PROTM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PROT.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14PROT.
