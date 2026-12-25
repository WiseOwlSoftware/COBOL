      *>--- conformance-case
      *> id: pb7958-one-externalized-class-two-actuals
      *> rules: [GR-9.3.12-p4, 2002-GR-9.3.12-p4, 2014-GR-9.3.12-p4]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the general rule
      *>    is a requirement on the source text: the two externalized
      *>    names are written in it", conflict: "the two expansions of
      *>    one parameterized class with different actual parameters,
      *>    which have one externalized name"}
      *> control: pb7958-one-externalized-class-two-actuals-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB7958. "If two classes expand a parameterized class
      *> with different actual parameters, they are not the same class
      *> instance and shall not have the same externalized class-name"
      *> (2002, 2014 and 2023 9.3.12). FirstBox and OtherBox are two
      *> words of one REPOSITORY paragraph, so no word is written
      *> twice; both externalize "Shared", the one of Elem and the
      *> other of Elem2, and the second is refused. The conforming
      *> twin is pb7958_expansion_is_its_externalized_name.
       IDENTIFICATION DIVISION.
       CLASS-ID. Elem INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS Elem.
       IDENTIFICATION DIVISION.
       CLASS-ID. Elem2 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS Elem2.
       IDENTIFICATION DIVISION.
       CLASS-ID. Box INHERITS BASE USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS T.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Bump AS "Bump".
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X.
       PROCEDURE DIVISION RETURNING RES.
           ADD 1 TO CNT
           MOVE CNT TO RES
           GOBACK.
       END METHOD Bump.
       END FACTORY.
       END CLASS Box.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Elem
           CLASS Elem2
           CLASS Box
<<         CLASS FirstBox AS "Shared" EXPANDS Box
               USING Elem
<<         CLASS OtherBox AS "Shared" EXPANDS Box
               USING Elem2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X.
       PROCEDURE DIVISION.
           INVOKE FirstBox "Bump" RETURNING N
           DISPLAY "F " N
           INVOKE OtherBox "Bump" RETURNING N
           DISPLAY "O " N
           STOP RUN.
       END PROGRAM MAINP.
