      *>--- conformance-case
      *> id: pb6389-multiple-file-reel-relative-member-85
      *> rules: [1985-GR-VII.4.3.4-20]
      *> flag: {kind: syntax, at: [85], why: "the organization of each file of the reel is in the program", conflict: "the OPEN of a file of the reel and the file control entry of another file of the reel"}
      *> control: pb6389-multiple-file-reel-relative-member-85-control
      *> requires: [multiple-file-tape-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.3.4 GR20d: "Whenever a set of files resides on a
      *> multiple file reel, and one of this set of files is referenced
      *> in an OPEN statement, the following rules apply: ... d. Each
      *> of the files must be a sequential file." The MULTIPLE FILE
      *> TAPE clause (§1985:VII.2.11.1) puts F2 on the reel with F1.
      *> The message of WiseOwl names the organization of the member,
      *> RELATIVE (kb/Work PB6389). F2 is a relative file, so the OPEN
      *> of F1 breaks rule d. The two lines marked << disagree; in the
      *> control pb6389-multiple-file-reel-relative-member-85-control,
      *> which marks the same places, they agree.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85DCF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85DCFA.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "E85DCFB.DAT"
<<             ORGANIZATION IS RELATIVE.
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
