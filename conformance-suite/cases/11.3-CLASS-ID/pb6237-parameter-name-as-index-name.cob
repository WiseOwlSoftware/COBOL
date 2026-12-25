      *>--- conformance-case
      *> id: pb6237-parameter-name-as-index-name
      *> rules: [2002-GR-11.2.3-6, 2014-GR-11.3.3-6, GR-11.3.4-6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The rule says
      *>    where the source text of the definition may write the word"}
      *> control: pb6237-parameter-name-as-index-name-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:11.2.3 GR6: "Parameter-name-1 may be specified within
      *> this class definition only where a class-name or an
      *> interface-name is permitted." T is the parameter-name of the
      *> class, and the INDEXED BY phrase, where no class-name is
      *> permitted, declares it an index-name. The control names the
      *> index with another word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6237M.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN"
           STOP RUN.
       END PROGRAM P6237M.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6237 USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
<<        05 E PIC X OCCURS 3 INDEXED BY T.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS P6237.
