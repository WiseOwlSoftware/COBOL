      *>--- conformance-case
      *> id: set-second-index-name-3-a-data-item-85
      *> rules: [1985-SR-VI.6.23.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: set-second-receivers-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.3 SR1: "All references to index-name-1,
      *> identifier-1, and index-name-3 apply equally to all recursions
      *> thereof."
      *> N, an integer item, stands where format 2 has the second
      *> index-name-3. Fails if only the first receiver is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSRX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 9 INDEXED BY IX IY.
       01  N PIC 99 VALUE 0.
       01  R PIC 9 VALUE 0.
       01  N-E PIC Z9.
       01  R-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 2.
           SET IY TO 5.
           SET N R TO IX.
           MOVE N TO N-E.
           MOVE R TO R-E.
           DISPLAY N-E R-E.
<<         SET IX N UP BY 1.
           SET N TO IX.
           MOVE N TO N-E.
           DISPLAY N-E.
           SET N TO IY.
           MOVE N TO N-E.
           DISPLAY N-E.
           STOP RUN.
