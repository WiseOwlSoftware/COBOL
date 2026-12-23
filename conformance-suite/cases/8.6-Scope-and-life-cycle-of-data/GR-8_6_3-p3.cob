      *>--- conformance-case
      *> id: GR-8_6_3-p3
      *> rules: [GR-8.6.3-p3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.6.3 (GR-8.6.3-p3): "A file connector is given the
      *> external attribute by the presence of the EXTERNAL clause in
      *> the associated ..."
      *> A file connector without EXTERNAL is internal: the second
      *> program's is not open, status 48.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP-F4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "INTFILE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           CALL "SUBP-F4"
           CLOSE F
           STOP RUN.
       END PROGRAM MAINP-F4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP-F4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "INTFILE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
           MOVE "ABCD" TO FR
           WRITE FR
           DISPLAY "ST=" ST
           GOBACK.
       END PROGRAM SUBP-F4.
