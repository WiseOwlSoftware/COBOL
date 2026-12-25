      *>--- conformance-case
      *> id: sharing_clause_sets_the_mode
      *> rules: [2002-FMT-12.3.4.15.1, 2002-GR-12.3.4.15.2-1,
      *>    GR-12.4.5.15.3-1, GR-9.1.3-p2, 2002-GR-9.1.3-p2,
      *>    2014-GR-9.1.3-p2, 2014-DOC-A.4.6-1, 2014-DOC-A.4.6-3, 2014-DOC-A.4.6-5]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.15: the three forms of the clause.
      *> §2002:12.3.4.15.2 GR1: it "specifies the sharing mode to
      *> be used for the file unless it is overridden by the
      *> SHARING phrase of the OPEN statement". Five files name one
      *> physical file; the modes conflict as §2002:9.1.14 and
      *> §2002:9.1.12.8 say, and a conflict is I-O status 61.
      *> NO OTHER: while NOFILE is open for input, no other OPEN
      *> succeeds: 00, 61.
      *> READ ONLY: while ROFILE is open for input, an OPEN INPUT
      *> succeeds and an OPEN I-O does not: 00, 00, 61.
      *> ALL OTHER: two files open I-O together: 00, 00.
      *> The phrase overrides the clause: NOFILE opened SHARING
      *> WITH ALL OTHER lets ALL1 open: 00, 00.
      *> Fails if a clause is not read, or if the clause wins over
      *> the phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRCLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEED ASSIGN TO "SHRCLS.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT NOFILE ASSIGN TO "SHRCLS.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS
               LOCK MODE IS MANUAL SHARING WITH NO OTHER.
           SELECT ROFILE ASSIGN TO "SHRCLS.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS
               LOCK MODE IS MANUAL SHARING WITH READ ONLY.
           SELECT ALL1 ASSIGN TO "SHRCLS.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS
               LOCK MODE IS MANUAL SHARING WITH ALL OTHER.
           SELECT ALL2 ASSIGN TO "SHRCLS.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS
               LOCK MODE IS MANUAL SHARING ALL.
       DATA DIVISION.
       FILE SECTION.
       FD  SEED.
       01  SEED-REC PIC X(5).
       FD  NOFILE.
       01  NO-REC PIC X(5).
       FD  ROFILE.
       01  RO-REC PIC X(5).
       FD  ALL1.
       01  ALL1-REC PIC X(5).
       FD  ALL2.
       01  ALL2-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEED
           MOVE "FIRST" TO SEED-REC
           WRITE SEED-REC
           CLOSE SEED
           OPEN INPUT NOFILE
           DISPLAY "NO OTHER " FS
           OPEN INPUT ALL1
           DISPLAY "INPUT BESIDE IT " FS
           CLOSE NOFILE
           OPEN INPUT ROFILE
           DISPLAY "READ ONLY " FS
           OPEN INPUT ALL1
           DISPLAY "INPUT BESIDE IT " FS
           OPEN I-O ALL2
           DISPLAY "I-O BESIDE IT " FS
           CLOSE ROFILE ALL1
           OPEN I-O ALL1
           DISPLAY "ALL OTHER " FS
           OPEN I-O ALL2
           DISPLAY "I-O BESIDE IT " FS
           CLOSE ALL1 ALL2
           OPEN INPUT SHARING WITH ALL OTHER NOFILE
           DISPLAY "OVERRIDDEN " FS
           OPEN INPUT ALL1
           DISPLAY "INPUT BESIDE IT " FS
           CLOSE NOFILE ALL1
           STOP RUN.
