      *>--- conformance-case
      *> id: 1985-SR-III_2-p69-control-85
      *> rules: [1985-SR-III.2-p69]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:III.2 p69: "When used in the general formats, 'data-name'
      *> represents a word which must not be reference-modified,
      *> subscripted, or qualified unless specifically permitted by the
      *> rules of the format."
      *> Three formats with a data-name that is a word alone: "FILE
      *> STATUS IS data-name-1" (§1985:VIII.2.3.2), "RELATIVE KEY IS
      *> data-name-1" (§1985:VIII.2.3.2) and "REDEFINES data-name-2"
      *> (§1985:VI.5.10.2).
      *> Derivation: the WRITE and the READ of record 2 succeed (00);
      *> the redefining item C shows what A holds.
      *> The control of 1985-SR-III_2-p69-reference-modified-85,
      *> 1985-SR-III_2-p69-subscripted-85 and
      *> 1985-SR-III_2-p69-qualified-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P69CTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p69ctl.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS PIC X(2).
       01  RK PIC 9(2) VALUE 2.
       01  RK-TABLE.
           05  RKT PIC 9(2) OCCURS 3 TIMES.
       01  G.
           05  A PIC X(2) VALUE "GA".
           05  C REDEFINES A PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO RKT (1).
           OPEN OUTPUT F.
           MOVE "TWO" TO F-REC.
           WRITE F-REC INVALID KEY DISPLAY "INVALID KEY".
           DISPLAY "WRITE " FS.
           CLOSE F.
           OPEN INPUT F.
           READ F INVALID KEY DISPLAY "INVALID KEY".
           DISPLAY "READ " FS " " F-REC.
           CLOSE F.
           DISPLAY "C " C.
           STOP RUN.
