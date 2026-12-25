      *>--- conformance-case
      *> id: add-1985-composite-format-3
      *> rules: [1985-SR-VI.6.6.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: add-1985-composite-format-3-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.6.6.3 SR3: the composite of operands shall not contain
      *> more than 18 digits. Format 3, each pair of corresponding items
      *> by itself: the pair A has 10 integer digits and 9 decimal
      *> places. The control writes 8; its two pairs together would
      *> still span 19. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCP3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC 9(10) VALUE 1.
          05 B PIC V9(9) VALUE 0.
       01 H.
          05 A PIC V9(9) VALUE 0.
          05 B PIC V9(9) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
<<         ADD CORRESPONDING G TO H
           DISPLAY "DONE"
           STOP RUN.
