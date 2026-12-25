      *>--- conformance-case
      *> id: file-described-in-both-programs-85
      *> rules: [1985-SR-VII.2.3.3-2, 1985-SR-VIII.2.3.3-2,
      *>    1985-SR-IX.2.3.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.3.3 SR2 (§1985:VIII.2.3.3 SR2 and §1985:IX.2.3.3
      *> SR2 the same): "Each file-name specified in the SELECT clause
      *> must have a file description entry in the Data Division of the
      *> same program." The containing program and the contained one
      *> each select and describe a sequential, a relative and an
      *> indexed file under the same names; those of the containing
      *> program are global. The control of sequential-, relative- and
      *> indexed-file-described-in-the-container-only-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85NCO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "R85NCOFS.DAT".
           SELECT FR ASSIGN TO "R85NCOFR.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT FX ASSIGN TO "R85NCOFX.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS FX-K.
       DATA DIVISION.
       FILE SECTION.
       FD  FS IS GLOBAL.
       01  FS-REC.
           05  FS-K PIC X(2).
           05  FS-V PIC X(3).
       FD  FR IS GLOBAL.
       01  FR-REC.
           05  FR-K PIC X(2).
           05  FR-V PIC X(3).
       FD  FX IS GLOBAL.
       01  FX-REC.
           05  FX-K PIC X(2).
           05  FX-V PIC X(3).
       PROCEDURE DIVISION.
       OUTER-P.
           CALL "R85NCI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85NCI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "R85NCIFS.DAT".
           SELECT FR ASSIGN TO "R85NCIFR.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT FX ASSIGN TO "R85NCIFX.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS FX-K.
       DATA DIVISION.
       FILE SECTION.
       FD  FS.
       01  FS-REC.
           05  FS-K PIC X(2).
           05  FS-V PIC X(3).
       FD  FR.
       01  FR-REC.
           05  FR-K PIC X(2).
           05  FR-V PIC X(3).
       FD  FX.
       01  FX-REC.
           05  FX-K PIC X(2).
           05  FX-V PIC X(3).
       PROCEDURE DIVISION.
       INNER-P.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM R85NCI.
       END PROGRAM R85NCO.
