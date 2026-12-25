      *>--- conformance-case
      *> id: repository-program-definition-follows
      *> rules: [SR-12.3.8.3-14, 2014-SR-12.3.7.2-14,
      *>    2002-SR-12.2.7.2-14, GR-12.3.8.4-10]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the specifier names a program whose definition only
      *>    follows, which the source text shows"}
      *> control: repository-program-definition-follows-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR14 - program-prototype-name-1 shall be "the
      *> name of a program prototype specified in this compilation
      *> group", "the name of a program definition specified
      *> previously in this compilation group" or "the name of a
      *> program for which information exists in the external
      *> repository": the definition of RPDFLT follows, and there is
      *> no prototype.
      *> So §2023:12.3.8.4 GR10 a) has no "program definition specified
      *> previously in the same compilation group" to take details from.
      *> Fails if a compiler takes a definition anywhere in the
      *> compilation group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPDFMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         PROGRAM RPDFLT.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RPDFMN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPDFLT.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM RPDFLT.
