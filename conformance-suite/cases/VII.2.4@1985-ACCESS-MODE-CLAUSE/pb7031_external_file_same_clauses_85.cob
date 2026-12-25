      *>--- conformance-case
      *> id: pb7031_external_file_same_clauses_85
      *> rules: [1985-GR-VII.2.4.3-3, 1985-GR-VII.2.7.4-6,
      *>     1985-GR-VII.2.6.3-1, 1985-GR-VII.2.3.4-1]
      *> accept: [85]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.4.3 GR3 and §1985:VII.2.7.4 GR6: "If the associated
      *> file connector is an external file connector, every file
      *> control entry in the run unit which is associated with that
      *> file connector must specify the same access mode" and "all
      *> PADDING CHARACTER clauses in the run unit which are associated
      *> with that file connector must have the same specifications. If
      *> data-name-1 is specified, it must reference an external data
      *> item." The file EF is EXTERNAL; the main program and the
      *> contained program each name it in a file control entry with
      *> ORGANIZATION IS SEQUENTIAL, ACCESS MODE IS SEQUENTIAL and
      *> PADDING CHARACTER IS EXT-PAD, the same specifications, and
      *> EXT-PAD is an external data item in both. One file connector
      *> results, so the contained program's WRITE goes to the file
      *> the main program opened: §1985:VII.2.6.3 GR1, the file is
      *> sequential from its creation. The main program writes MAIN-ONE,
      *> the contained program writes SUB-TWO, the main program writes
      *> MAIN-THR, then reads the file back from the start.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "pb7031m.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               PADDING CHARACTER IS EXT-PAD.
       DATA DIVISION.
       FILE SECTION.
       FD  EF EXTERNAL.
       01  E-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  EXT-PAD PIC X EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "*" TO EXT-PAD.
           OPEN OUTPUT EF.
           MOVE "MAIN-ONE" TO E-REC.
           WRITE E-REC.
           CALL "PB7031N".
           MOVE "MAIN-THR" TO E-REC.
           WRITE E-REC.
           CLOSE EF.
           OPEN INPUT EF.
           PERFORM 3 TIMES
               READ EF AT END DISPLAY "EF EMPTY" END-READ
               DISPLAY "READ " E-REC
           END-PERFORM.
           CLOSE EF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "pb7031m.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               PADDING CHARACTER IS EXT-PAD.
       DATA DIVISION.
       FILE SECTION.
       FD  EF EXTERNAL.
       01  E-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  EXT-PAD PIC X EXTERNAL.
       PROCEDURE DIVISION.
       SUB-PARA.
           MOVE "SUB-TWO" TO E-REC.
           WRITE E-REC.
           EXIT PROGRAM.
       END PROGRAM PB7031N.
       END PROGRAM PB7031M.
