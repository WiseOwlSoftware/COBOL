      *>--- conformance-case
      *> id: subtract-composite-of-a-later-sender-85
      *> rules: [1985-SR-VI.6.26.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: subtract-composite-of-later-operands-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.26.3 SR3: "The composite of operands must not
      *> contain more than 18 digits", and "In format 1 the composite of
      *> operands is determined by using all of the operands in a given
      *> statement." W and V make 10 digits; with A, the second operand
      *> before FROM, the ten integer places and the nine decimal places
      *> of V give 19. Fails if only the first operand before FROM is
      *> used.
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
<<         SUBTRACT W A FROM V.
           SUBTRACT A FROM N C.
           MOVE N TO N-E.
           DISPLAY N-E.
           STOP RUN.
