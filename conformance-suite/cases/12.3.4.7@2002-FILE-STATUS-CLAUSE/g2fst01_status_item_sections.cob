      *>--- conformance-case
      *> id: g2fst01_status_item_sections
      *> rules: [2002-SR-12.3.4.7.2-2, 2014-SR-12.4.4.7.2-2,
      *>    SR-12.4.5.8.3-2, GR-12.4.5.8.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.8.3 SR2 (§2014:12.4.4.7.2 SR2 and §2002:12.3.4.7.2
      *> SR2 the same): data-name-1 is a "two-character data item of the
      *> category alphanumeric, defined in the working-storage,
      *> local-storage, or linkage section."
      *> One FILE STATUS item from each section: WFS of the
      *> working-storage section, LFS of the local-storage section, KFS
      *> of the linkage section, which is the caller's WFS2. Each file is
      *> OPTIONAL and absent, so OPEN INPUT is successful with the I-O
      *> status 05 (§2023:9.1.13.2) and the status is in the item of the
      *> entry.
      *> Fails if an item of one of the sections is refused, or if the
      *> status does not reach it (??).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FST01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL F0 ASSIGN TO "G2FST01W-ABSENT.DAT"
               FILE STATUS IS WFS.
       DATA DIVISION.
       FILE SECTION.
       FD  F0.
       01  R0          PIC X(4).
       WORKING-STORAGE SECTION.
       01  WFS         PIC XX VALUE "??".
       01  WFS2        PIC XX VALUE "??".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT F0.
           DISPLAY "WS=" WFS.
           CALL "G2FST01S" USING WFS2.
           DISPLAY "CALLER SEES " WFS2.
           STOP RUN.
       END PROGRAM G2FST01.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FST01S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL F1 ASSIGN TO "G2FST01L-ABSENT.DAT"
               FILE STATUS IS LFS.
           SELECT OPTIONAL F2 ASSIGN TO "G2FST01K-ABSENT.DAT"
               FILE STATUS IS KFS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1          PIC X(4).
       FD  F2.
       01  R2          PIC X(4).
       LOCAL-STORAGE SECTION.
       01  LFS         PIC XX VALUE "??".
       LINKAGE SECTION.
       01  KFS         PIC XX.
       PROCEDURE DIVISION USING KFS.
       MAIN-P.
           OPEN INPUT F1.
           DISPLAY "LOCAL=" LFS.
           OPEN INPUT F2.
           GOBACK.
       END PROGRAM G2FST01S.
