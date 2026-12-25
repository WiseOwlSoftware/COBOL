      *>--- conformance-case
      *> id: perform-after-variable-changed-in-the-range-85
      *> rules: [1985-GR-VI.6.21.4-10]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.4 GR10d: a change of the AFTER variable during the
      *> execution of the range is taken into account and affects the
      *> operation of the PERFORM statement. The range sets J from 2 to 4,
      *> so 5 follows and 3 and 4 are never displayed.
      *> Fails if the PERFORM counts on a copy of J.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PFAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  I PIC 9.
           05  J PIC 9.
       PROCEDURE DIVISION.
       P1.
           PERFORM A1 VARYING I FROM 1 BY 1 UNTIL I > 2
               AFTER J FROM 1 BY 1 UNTIL J > 5.
           STOP RUN.
       A1.
           DISPLAY "A " G.
           IF J = 2 MOVE 4 TO J.
