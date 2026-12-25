      *>--- conformance-case
      *> id: repository-program-specifier-of-a-function
      *> rules: [GR-8.13-p1, 2014-GR-8.13-p1, 2002-GR-8.13-p2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the rule of the
      *>    program-specifier is a syntax rule"}
      *> control: repository_program_by_its_externalized_name
      *> files: [C8BRFN.cbl]
      *> compilations: ["C8BRFN.cbl update", "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:8.13 p1 (§2002:8.13 p2): the external repository has "the type of the
      *> source unit - program, function, class, or interface". C8BRFN,
      *> compiled first with the update asked for, is a function. The
      *> marked program-specifier names it, and its name shall be "the
      *> name of a program for which information exists in the external
      *> repository" (§2023:12.3.8.3 SR14).
      *> Fails if the repository keeps the name without the type: the
      *> specifier is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRPF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         PROGRAM C8BRFN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM C8BRPF.
