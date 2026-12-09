      *>--- conformance-case
      *> id: pb6741-nonexternal-redefines-relative-key-refused
      *> rules: [1985-GR-VIII.2.4.4-8]
      *> source-format: fixed
      *>---
      *> kb/Work PB6741, the refused side. EXT-K carries no EXTERNAL
      *> clause, so REL-KEY, described under EXT-R which REDEFINES it,
      *> is no external data item, and §1985:VIII.2.4.4 GR8 refuses it
      *> as the RELATIVE KEY of the EXTERNAL file EXT-REL (COBOL1624).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6741B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6741b.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS REL-KEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX EXTERNAL.
       01  EXT-K.
           05  FILLER PIC X(4).
       01  EXT-R REDEFINES EXT-K.
           05  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
