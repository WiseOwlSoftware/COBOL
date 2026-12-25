      *>--- conformance-case
      *> id: subtract-composite-of-a-later-receiver-85
      *> rules: [1985-SR-VI.6.26.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: subtract-composite-of-later-operands-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.26.3 SR3: "The composite of operands must not
      *> contain more than 18 digits", and "In format 1 the composite of
      *> operands is determined by using all of the operands in a given
      *> statement." A and N make 10 digits; the nine decimal places of
      *> V, the second item after FROM, bring them to 19. Fails if only
      *> the first item after FROM is used.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCLO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 0.
       01  A PIC 9(10) VALUE 0.
       01  N PIC 9(4) VALUE 9.
       01  V PIC V9(9) VALUE 0.
       01  C PIC V9(8) VALUE 0.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           SUBTRACT W A FROM C.
<<         SUBTRACT A FROM N V.
           MOVE N TO N-E.
           DISPLAY N-E.
           STOP RUN.
