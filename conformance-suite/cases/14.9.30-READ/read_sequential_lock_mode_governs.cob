      *>--- conformance-case
      *> id: read_sequential_lock_mode_governs
      *> rules: [GR-14.9.30.4-7, 2014-GR-14.9.29.3-7,
      *>    2002-GR-14.8.29.3-6, 2002-GR-12.3.4.8.3-4,
      *>    2014-GR-12.4.4.8.3-4, GR-12.4.5.9.4-4,
      *>    2002-GR-14.8.29.3-10]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.3 GR6, §2014:14.9.29.3 GR7 and §2023:14.9.30.4
      *> GR7 stand under ALL FORMATS: "Whether record locking is in
      *> effect is determined by the rules specified in" the LOCK MODE
      *> clause. Here the READ is sequential. A1 has LOCK MODE IS
      *> AUTOMATIC, so its READ NEXT locks record 1 (§2023:12.4.5.9.4
      *> GR4) and that of A2, another connector of the file, has the
      *> status 51. N1 and N2 have a SHARING clause and no LOCK MODE
      *> clause, so no record is locked (§2023:12.4.5.9.4 GR1) and both
      *> read it. A compiler that lets only a random READ lock displays
      *> 00 for A2, one that locks in every READ displays 51 for N2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3RSL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT W ASSIGN TO "A3RSL.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT A1 ASSIGN TO "A3RSL.DAT"
               ORGANIZATION IS RELATIVE
               SHARING WITH ALL OTHER LOCK MODE IS AUTOMATIC
               FILE STATUS IS S1.
           SELECT A2 ASSIGN TO "A3RSL.DAT"
               ORGANIZATION IS RELATIVE
               SHARING WITH ALL OTHER LOCK MODE IS AUTOMATIC
               FILE STATUS IS S2.
           SELECT N1 ASSIGN TO "A3RSL.DAT"
               ORGANIZATION IS RELATIVE
               SHARING WITH READ ONLY FILE STATUS IS S3.
           SELECT N2 ASSIGN TO "A3RSL.DAT"
               ORGANIZATION IS RELATIVE
               SHARING WITH READ ONLY FILE STATUS IS S4.
       DATA DIVISION.
       FILE SECTION.
       FD  W.
       01  WR PIC X(4).
       FD  A1.
       01  A1R PIC X(4).
       FD  A2.
       01  A2R PIC X(4).
       FD  N1.
       01  N1R PIC X(4).
       FD  N2.
       01  N2R PIC X(4).
       WORKING-STORAGE SECTION.
       01  S1 PIC XX.
       01  S2 PIC XX.
       01  S3 PIC XX.
       01  S4 PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT W
           MOVE "R001" TO WR
           WRITE WR
           CLOSE W
           OPEN INPUT A1 A2
           READ A1 NEXT RECORD
           DISPLAY "A1 " S1 " " A1R
           READ A2 NEXT RECORD
           DISPLAY "A2 " S2
           CLOSE A1 A2
           OPEN INPUT N1 N2
           READ N1 NEXT RECORD
           DISPLAY "N1 " S3 " " N1R
           READ N2 NEXT RECORD
           DISPLAY "N2 " S4 " " N2R
           CLOSE N1 N2
           STOP RUN.
