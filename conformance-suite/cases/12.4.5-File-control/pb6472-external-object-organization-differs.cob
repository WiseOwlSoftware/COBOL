      *>--- conformance-case
      *> id: pb6472-external-object-organization-differs
      *> rules: [GR-12.4.5.3-1, 2014-GR-12.4.4.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6472 - §2023:12.4.5.3 GR1: "all file control entries
      *> in the run unit that reference this file connector shall
      *> have" the same organization; §2023:9.1.5 GR1: "An external
      *> file connector may be referenced from any runtime element that
      *> describes that file connector", a class's OBJECT among them.
      *> The program describes the external file EF as SEQUENTIAL and
      *> the OBJECT of class P6472C describes it as RELATIVE, so the
      *> second entry is refused, as it is between two programs.
      *> conformance:oo_external_file_shared is the legal side.
      *> Fails if the compiler reads only the programs' entries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6472A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6472C.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "p6472a.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 P-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 T USAGE OBJECT REFERENCE P6472C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P6472C "NEW" RETURNING T.
           OPEN OUTPUT EF.
           CLOSE EF.
           STOP RUN.
       END PROGRAM P6472A.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6472C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "p6472a.dat"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 O-REC PIC X(10).
       PROCEDURE DIVISION.
       METHOD-ID. PUTREC.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "OBJWROTE12" TO O-REC.
       END METHOD PUTREC.
       END OBJECT.
       END CLASS P6472C.
