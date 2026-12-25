      *>--- conformance-case
      *> id: set-second-receivers-85-control
      *> rules: [1985-SR-VI.6.23.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.3 SR1: "All references to index-name-1,
      *> identifier-1, and index-name-3 apply equally to all recursions
      *> thereof."
      *> The control of the two tests whose second receiver is wrong.
      *> N and R are integers and become 2; IX and IY are index-names and
      *> rise from 2 and 5 to 3 and 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSRC.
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
           SET IX IY UP BY 1.
           SET N TO IX.
           MOVE N TO N-E.
           DISPLAY N-E.
           SET N TO IY.
           MOVE N TO N-E.
           DISPLAY N-E.
           STOP RUN.
