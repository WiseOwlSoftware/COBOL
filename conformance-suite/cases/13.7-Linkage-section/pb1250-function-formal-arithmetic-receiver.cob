      *>--- conformance-case
      *> id: pb1250-function-formal-arithmetic-receiver
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1250-function-formal-other-receivers-control
      *> source-format: fixed
      *>---
      *> §2023:13.7.3 SR5 (§2014:13.7.2 SR5, §2002:13.6.2 SR5): "A
      *> formal parameter of a function shall not be used as a
      *> receiving operand." ADD 1 TO P-X stores into the formal
      *> parameter P-X (kb/Work PB1250). Fails if only a MOVE statement
      *> has its receiving operand checked.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB1250AF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P-X PIC 9(4).
       01  P-R PIC 9(4).
       PROCEDURE DIVISION USING P-X RETURNING P-R.
       P-MAIN.
           MOVE P-X TO P-R
<<         ADD 1 TO P-X
           MOVE "3" TO P-R (1:1)
           GOBACK.
       END FUNCTION PB1250AF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1250AM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB1250AF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(4) VALUE 12.
       01  B PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION PB1250AF(A) TO B
           DISPLAY B
           STOP RUN.
       END PROGRAM PB1250AM.
