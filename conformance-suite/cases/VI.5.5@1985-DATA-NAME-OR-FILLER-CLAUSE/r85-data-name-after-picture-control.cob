      *>--- conformance-case
      *> id: r85-data-name-after-picture-control
      *> rules: [1985-SR-VI.5.5.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.5.3 SR1: "In the File, Working-Storage,
      *> Communication, and Linkage Sections, data-name-1 or the key
      *> word FILLER, if either is specified, must be the first word
      *> following the level-number in each data description entry."
      *> The program without the violation; the control of
      *> r85-data-name-after-picture.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
