      *>--- conformance-case
      *> id: pb6472-external-factory-organization-differs
      *> rules: [GR-12.4.5.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6472, the FACTORY arm - §2023:12.4.5.3 GR1: "all
      *> file control entries in the run unit that reference this file
      *> connector shall have" the same organization; §2023:9.1.5 GR1:
      *> "An external file connector may be referenced from any runtime
      *> element that describes that file connector". The program
      *> describes the external file EF as SEQUENTIAL and the FACTORY
      *> of class P6472F describes it as RELATIVE, so the second entry
      *> is refused, as it is between two programs.
      *> Fails if the compiler reads only the programs' entries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6472B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6472F.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "p6472b.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 P-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P6472F "PUTREC".
           OPEN OUTPUT EF.
           CLOSE EF.
           STOP RUN.
       END PROGRAM P6472B.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6472F INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "p6472b.dat"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
       METHOD-ID. PUTREC.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "FACWROTE12" TO F-REC.
       END METHOD PUTREC.
       END FACTORY.
       END CLASS P6472F.
