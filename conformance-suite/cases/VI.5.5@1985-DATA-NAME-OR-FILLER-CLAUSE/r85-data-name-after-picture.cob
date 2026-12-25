      *>--- conformance-case
      *> id: r85-data-name-after-picture
      *> rules: [1985-SR-VI.5.5.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-data-name-after-picture-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.5.3 SR1: "In the File, Working-Storage,
      *> Communication, and Linkage Sections, data-name-1 or the key
      *> word FILLER, if either is specified, must be the first word
      *> following the level-number in each data description entry."
      *> The data-name A follows the PICTURE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBDF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  PIC X(4) A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
