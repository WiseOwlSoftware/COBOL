      *>--- conformance-case
      *> id: r85-data-name-after-picture-in-communication
      *> rules: [1985-SR-VI.5.5.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-data-name-first-in-communication
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.5.3 SR1: "In the File, Working-Storage,
      *> Communication, and Linkage Sections, data-name-1 or the key
      *> word FILLER, if either is specified, must be the first word
      *> following the level-number in each data description entry."
      *> CA, in the Communication Section, follows the PICTURE
      *> clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85DNC.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDI FOR INPUT.
       01  C-R.
<<         05  PIC X(87) CA.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
