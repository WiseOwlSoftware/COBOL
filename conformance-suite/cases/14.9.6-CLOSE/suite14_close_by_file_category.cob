      *>--- conformance-case
      *> id: suite14_close_by_file_category
      *> rules: [GR-14.9.6.4-2, 2014-GR-14.9.6.3-2, 2002-GR-14.8.6.3-2,
      *>    1985-GR-VII.4.2.4-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:14.9.6.3 GR2: "For the purpose of showing the effect of
      *> various types of CLOSE statements as applied to various
      *> storage media, all files are divided into the following
      *> categories".
      *> A program chooses between the category "A file with
      *> organization other than sequential, that resides on a mass
      *> storage device" and the ones of a sequential file; whether the
      *> medium of the sequential file has units is not the program's
      *> to choose. A CLOSE statement without a phrase is successful
      *> for every category: FS (sequential), FR (relative) and FX
      *> (indexed) each give I-O status 00, and each file is then
      *> opened again and read, so the file and its record are complete
      *> after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CLOCA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "s14clofs.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT FR ASSIGN TO "s14clofr.dat"
               ORGANIZATION IS RELATIVE
               FILE STATUS IS ST-R.
           SELECT FX ASSIGN TO "s14clofx.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS FX-KEY
               FILE STATUS IS ST-X.
       DATA DIVISION.
       FILE SECTION.
       FD  FS.
       01  FS-REC PIC X(6).
       FD  FR.
       01  FR-REC PIC X(6).
       FD  FX.
       01  FX-REC.
           05  FX-KEY PIC X(2).
           05  FX-DAT PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-S PIC X(2).
       01  ST-R PIC X(2).
       01  ST-X PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FS FR FX.
           MOVE "SEQREC" TO FS-REC.
           WRITE FS-REC.
           MOVE "RELREC" TO FR-REC.
           WRITE FR-REC INVALID KEY DISPLAY "FR ?".
           MOVE "IXDREC" TO FX-REC.
           WRITE FX-REC INVALID KEY DISPLAY "FX ?".
           CLOSE FS.
           CLOSE FR.
           CLOSE FX.
           DISPLAY "CLOSE " ST-S " " ST-R " " ST-X.
           OPEN INPUT FS FR FX.
           DISPLAY "OPEN  " ST-S " " ST-R " " ST-X.
           READ FS AT END DISPLAY "FS ?".
           READ FR AT END DISPLAY "FR ?".
           READ FX AT END DISPLAY "FX ?".
           DISPLAY FS-REC " " FR-REC " " FX-REC.
           CLOSE FS FR FX.
           DISPLAY "CLOSE " ST-S " " ST-R " " ST-X.
           STOP RUN.
