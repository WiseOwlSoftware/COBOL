      *>--- conformance-case
      *> id: duplicate_condition_names_that_nothing_references_85
      *> rules: [1985-SR-IV.4.3.8.6-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.6 p1: "If explicitly referenced, a
      *> condition-name must be unique or be made unique through
      *> qualification and/or subscripting". Two condition-names of the
      *> conditional variable A are C. No qualifier tells them apart,
      *> but no statement references either, so nothing is wrong. The
      *> program shows its items and the condition-name D.
      *> Fails if the second C is refused where it is declared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNDUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X VALUE "1".
               88  C VALUE "1".
               88  C VALUE "2".
           05  B PIC X VALUE "3".
               88  D VALUE "3".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY G.
           IF D DISPLAY "D".
           STOP RUN.
