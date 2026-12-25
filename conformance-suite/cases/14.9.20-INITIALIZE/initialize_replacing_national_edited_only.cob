      *>--- conformance-case
      *> id: initialize_replacing_national_edited_only
      *> rules: [2002-GR-14.8.19.3-2, 2014-GR-14.9.19.3-2,
      *>    GR-14.9.20.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.4 (§2014:14.9.19.3, §2002:14.8.19.3) GR2: "The
      *> keywords in category-name correspond to a category of data".
      *> N1 is of category national and N2 of category national-edited.
      *> 1: NATIONAL-EDITED reaches N2 alone, which edits the literal
      *> (GR4: an implicit MOVE).
      *> 2: NATIONAL reaches N1 alone.
      *> Fails if one of the two words selects the other category too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ININATED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 N1 PIC NN.
           05 N2 PIC N/N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"xy" TO N1
           MOVE N"cd" TO N2
           INITIALIZE G REPLACING NATIONAL-EDITED DATA BY N"ab"
           IF N1 = N"xy"
               DISPLAY "1 NATIONAL ITEM UNCHANGED"
           END-IF
           IF N2 = N"a/b"
               DISPLAY "1 NATIONAL-EDITED ITEM REPLACED"
           END-IF
           INITIALIZE G REPLACING NATIONAL DATA BY N"ef"
           IF N1 = N"ef"
               DISPLAY "2 NATIONAL ITEM REPLACED"
           END-IF
           IF N2 = N"a/b"
               DISPLAY "2 NATIONAL-EDITED ITEM UNCHANGED"
           END-IF
           STOP RUN.
