      *>--- conformance-case
      *> id: repository_update_asked_for
      *> rules: [GR-8.13-p3, 2002-GR-8.13-p4, 2014-GR-8.13-p3]
      *> accept: {from: 2002}
      *> files: [C8BREPU.cbl]
      *> compilations: ["C8BREPU.cbl update", "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:8.13 p3: "The implementor shall provide a mechanism that
      *> allows the user to specify whether to update the external
      *> repository when a compilation unit is compiled." The adapter
      *> names it. C8BREPU is compiled first, with the update asked for,
      *> so the repository has its information; the PROGRAM specifier of
      *> this program names it (§2023:12.3.8.3 SR14) and the CALL takes
      *> its details from there (§2023:12.3.8.4 GR10c).
      *> Fails if the first compilation does not update the repository:
      *> the specifier is then refused. repository_update_declined is
      *> the same program after a compilation that declines the update.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BREPN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM C8BREPU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       M1.
           CALL C8BREPU USING A
           STOP RUN.
       END PROGRAM C8BREPN.
