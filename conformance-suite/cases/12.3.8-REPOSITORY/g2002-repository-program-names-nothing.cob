      *>--- conformance-case
      *> id: g2002-repository-program-names-nothing
      *> rules: [SR-12.3.8.3-14, 2014-SR-12.3.7.2-14,
      *>    2002-SR-12.2.7.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-repository-program-names-nothing-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR14 - "the name of a program definition
      *> specified previously in this compilation group": the specifier
      *> has no literal, and RNPNONE names no program of the compilation
      *> group or of the external repository.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNPUB.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM RNPUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNPMNB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         PROGRAM RNPNONE.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RNPMNB.
