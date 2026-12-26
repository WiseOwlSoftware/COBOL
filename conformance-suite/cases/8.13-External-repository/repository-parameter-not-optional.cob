      *>--- conformance-case
      *> id: repository-parameter-not-optional
      *> rules: [GR-8.13-p1, 2002-GR-8.13-p2, 2014-GR-8.13-p1,
      *>    SR-14.9.4.3-24, 2002-SR-14.8.4.2-21, 2014-SR-14.9.4.2-24]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The repository
      *>    gives the header of the program at the CALL."}
      *> control: repository_update_asked_for
      *> files: [C8BREPU.cbl]
      *> compilations: ["C8BREPU.cbl update", "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:8.13 p1 (§2002:8.13 p2, §2014:8.13 p1): the external
      *> repository has the description of the parameters of the source
      *> unit "and whether they are optional or not". C8BREPU is
      *> compiled first, with the update asked for; its one parameter
      *> has no OPTIONAL phrase.
      *> §2023:14.9.4.3 SR24 (§2002:14.8.4.2 SR21, §2014:14.9.4.2
      *> SR24): OMITTED is written for a formal parameter with the
      *> OPTIONAL phrase only.
      *> Fails if a signature from the repository has each of its
      *> parameters as optional: the CALL is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BREPNO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM C8BREPU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       M1.
<<         CALL C8BREPU USING OMITTED
           STOP RUN.
       END PROGRAM C8BREPNO.
