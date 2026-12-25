      *>--- conformance-case
      *> id: argument_and_formal_parameter_are_one_item
      *> rules: [GR-8.6.7-3, 2014-GR-8.6.6-3, 2002-GR-8.6.6-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.6.7 (3), §2014:8.6.6 (3), §2002:8.6.6 (3): an
      *> argument that is passed by reference is a common data item
      *> of the two runtime elements, which may name it differently.
      *> W is passed twice, so P and Q name one item: what is stored
      *> in P is read in Q, before the return. X is an external item
      *> and also the argument R: what is stored in R is read in X,
      *> and the reverse.
      *> Fails if the arguments are copied at the call and back at
      *> the return: Q still holds ABCD and X still holds EXT1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMMON1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "ABCD".
       01  X EXTERNAL PIC X(4).
       PROCEDURE DIVISION.
       P1.
           MOVE "EXT1" TO X
           CALL "COMMON2" USING BY REFERENCE W W X
           DISPLAY "W " W
           DISPLAY "X " X
           STOP RUN.
       END PROGRAM COMMON1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMMON2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X EXTERNAL PIC X(4).
       LINKAGE SECTION.
       01  P PIC X(4).
       01  Q PIC X(4).
       01  R PIC X(4).
       PROCEDURE DIVISION USING P Q R.
       P2.
           MOVE "PPPP" TO P
           DISPLAY "Q " Q
           MOVE "QQ" TO Q (3:2)
           DISPLAY "P " P
           MOVE "RRRR" TO R
           DISPLAY "X " X
           MOVE "EXT2" TO X
           DISPLAY "R " R
           GOBACK.
       END PROGRAM COMMON2.
