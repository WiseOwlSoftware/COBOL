      *>--- conformance-case
      *> id: pb6389-multiple-file-reel-relative-member-85-control
      *> rules: [1985-GR-VII.4.3.4-20]
      *> accept: [85]
      *> requires: [multiple-file-tape-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.3.4 GR20d: "Whenever a set of files resides on a
      *> multiple file reel, and one of this set of files is referenced
      *> in an OPEN statement, the following rules apply: ... d. Each
      *> of the files must be a sequential file." The MULTIPLE FILE
      *> TAPE clause (§1985:VII.2.11.1) puts F2 on the reel with F1.
      *> The message of WiseOwl names the organization of the member,
      *> RELATIVE (kb/Work PB6389). F2 is a sequential file. The
      *> control of pb6389-multiple-file-reel-relative-member-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85DCC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85DCCA.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "E85DCCB.DAT"
<<             ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS F1 POSITION 1
               F2 POSITION 2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       PROCEDURE DIVISION.
       P1.
<<         OPEN OUTPUT F1.
           MOVE "ONE1" TO R1.
           WRITE R1.
           CLOSE F1.
           DISPLAY "WRITTEN".
           STOP RUN.
