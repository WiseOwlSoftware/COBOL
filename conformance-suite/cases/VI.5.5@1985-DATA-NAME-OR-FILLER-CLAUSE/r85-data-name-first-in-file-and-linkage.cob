      *>--- conformance-case
      *> id: r85-data-name-first-in-file-and-linkage
      *> rules: [1985-SR-VI.5.5.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.5.3 SR1: "In the File, Working-Storage,
      *> Communication, and Linkage Sections, data-name-1 or the key
      *> word FILLER, if either is specified, must be the first word
      *> following the level-number in each data description entry."
      *> The program without the violation, in the File Section and
      *> in the Linkage Section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85DNK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "r85dnk.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05  FA PIC X(4).
       LINKAGE SECTION.
       01  LR.
           05  LA PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
