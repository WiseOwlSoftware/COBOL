      *>--- conformance-case
      *> id: repository_update_declined
      *> rules: [GR-8.13-p3, 2002-GR-8.13-p4, 2014-GR-8.13-p3]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the specifier
      *>    names a program the repository does not know, which breaks
      *>    12.3.8.3 SR14"}
      *> control: repository_update_asked_for
      *> files: [C8BREPU.cbl]
      *> compilations: [C8BREPU.cbl, "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:8.13 p3: the user specifies "whether to update the
      *> external repository when a compilation unit is compiled".
      *> C8BREPU is compiled first, with the update declined, so the
      *> repository has no information about it. The compilation group
      *> of this program has no prototype and no definition of that name
      *> either, and the specifier shall name one of these or "the name
      *> of a program for which information exists in the external
      *> repository" (§2023:12.3.8.3 SR14): a violation.
      *> Fails if the update takes place though it is declined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BREPF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         PROGRAM C8BREPU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       M1.
           CALL C8BREPU USING A
           STOP RUN.
       END PROGRAM C8BREPF.
