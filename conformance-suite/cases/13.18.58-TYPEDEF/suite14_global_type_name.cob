      *>--- conformance-case
      *> id: suite14_global_type_name
      *> rules: [GR-13.18.58.4-3, 2014-GR-13.18.58.3-3,
      *>    2002-GR-13.16.56.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.58.3 GR3: "The GLOBAL clause applies to the scope
      *> of the type-name. All other data description clauses and
      *> subordinate data descriptions are assumed by data defined
      *> using the type-name."
      *> S14GTYPI, contained in S14GTYPE, and S14GTYPJ, contained in
      *> S14GTYPI, define data with the type-name T of the outermost
      *> program: its scope includes them. The data they define assume
      *> the other clauses of T: A is JUSTIFIED (a shorter value goes
      *> to the right), B is edited.
      *> GLOBAL is not a clause of the data: M of S14GTYPE is not a
      *> global name, so M of S14GTYPJ, which S14GTYPI also has under
      *> that name, is its own item, and each program still has its own
      *> value after the calls.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF GLOBAL.
           05  A PIC X(4) JUSTIFIED RIGHT.
           05  B PIC ZZ9.
       01  M TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" TO A OF M
           MOVE 1 TO B OF M
           CALL "S14GTYPI"
           DISPLAY "OUTER [" A OF M B OF M "]"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GTYPI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  M TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "CDE" TO A OF M
           MOVE 22 TO B OF M
           CALL "S14GTYPJ"
           DISPLAY "INNER [" A OF M B OF M "]"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GTYPJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  M TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "F" TO A OF M
           MOVE 333 TO B OF M
           DISPLAY "THIRD [" A OF M B OF M "]"
           EXIT PROGRAM.
       END PROGRAM S14GTYPJ.
       END PROGRAM S14GTYPI.
       END PROGRAM S14GTYPE.
