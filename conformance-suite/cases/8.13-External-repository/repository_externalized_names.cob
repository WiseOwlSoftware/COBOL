      *>--- conformance-case
      *> id: repository_externalized_names
      *> rules: [GR-8.13-p1, 2002-GR-8.13-p2, 2014-GR-8.13-p1]
      *> accept: {from: 2002}
      *> files: [C8BRAW.cbl, C8BRMA.cbl]
      *> compilations: ["C8BRAW.cbl update", "C8BRMA.cbl update",
      *>    "{self}"]
      *> source-format: fixed
      *>---
      *> §2002:8.13: the information in the external repository includes
      *> "the externalized name of the source unit" and, for the
      *> methods, "details about the method's externalized name". The
      *> program C8BRAW and the method M1 of the class C8BRMA have
      *> another externalized name, that of their AS phrase. They are
      *> compiled apart, with the update asked for, and this program
      *> names them by the externalized names only: the program in the
      *> AS phrase of the REPOSITORY paragraph, the method in the INVOKE
      *> statement.
      *> A compiler whose repository holds the words of PROGRAM-ID and
      *> METHOD-ID finds neither.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P AS "C8BRAWEXT"
           CLASS C8BRMA.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL P
           INVOKE C8BRMA "C8BRMAEXT"
           STOP RUN.
       END PROGRAM C8BRAM.
