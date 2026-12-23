      *>--- conformance-case
      *> id: pb7684-release-global-fd-record-contained
      *> rules: [SR-14.9.32.3-1, 2002-SR-14.8.30.2-1,
      *>    2014-SR-14.9.30.2-1]
      *> source-format: fixed
      *>---
      *> kb/Work PB7684 - the record a contained program may release is a
      *> sort record. OUT-R is a GLOBAL record of a file described by an
      *> FD, so its RELEASE breaks §2002:14.8.30.2 SR1 (§2023:14.9.32.3
      *> SR1) "Record-name-1 shall be the name of a logical record in a
      *> sort-merge file description entry and it may be qualified". The
      *> control is pb7684_release_global_sort_record_contained.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7684C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-F ASSIGN TO "PB7684C.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-F.
       01  OUT-R GLOBAL PIC X(3).
       PROCEDURE DIVISION.
       M-P.
           CALL "RGFD"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGFD.
       PROCEDURE DIVISION.
       N-P.
           RELEASE OUT-R
           GOBACK.
       END PROGRAM RGFD.
       END PROGRAM PB7684C.
