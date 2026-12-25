      *>--- conformance-case
      *> id: add-1985-composite-format-3-second-pair
      *> rules: [1985-SR-VI.6.6.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: add-1985-composite-format-3-second-pair-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.6.6.3 SR3: "The composite of operands must not
      *> contain more than 18 digits"; SR3c: "In format 3 the
      *> composite of operands is determined separately for each pair
      *> of corresponding data items."
      *> The first pair, B, has 9 digits. The second pair, A, has 10
      *> integer digits and 9 decimal places: 19. Fails if the marked
      *> line is accepted in silence, as by a compiler that measures
      *> the first pair only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCP3S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 B PIC V9(9) VALUE .5.
          05 A PIC 9(10) VALUE 1.
       01 H.
          05 B PIC V9(9) VALUE .25.
          05 A PIC V9(9) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
<<         ADD CORRESPONDING G TO H
           IF B OF H = .75 DISPLAY "FIRST PAIR ADDED" END-IF
           STOP RUN.
