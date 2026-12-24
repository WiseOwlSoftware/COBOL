      *>--- conformance-case
      *> id: suite14_type_group_past_level_49
      *> rules: [GR-13.18.57.4-2, 2014-GR-13.18.57.3-2,
      *>    2002-GR-13.16.55.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.57.3 GR2: "If type-name-1 describes a group item:
      *> a) the subject of the entry is a group whose subordinate
      *> elements have the same names, descriptions, and hierarchy as
      *> the subordinate elements of type-name-1, b) the level-numbers
      *> of items subordinate to that group are adjusted, if necessary,
      *> to preserve the hierarchy of type-name-1, c) level-numbers in
      *> the resulting hierarchy may exceed 49".
      *> P has level-number 49, so TG, TA, TB and TC must be placed at
      *> levels above 49 (b, c). TA is referenced as TA OF TG OF P: the
      *> names and the hierarchy are those of T (a). TG of P is the
      *> group of TA and TB alone, and TC of P follows it. TB keeps its
      *> editing picture. Q is a second subject at level 1 with
      *> elements of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14TYP49.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
           05  TG.
               10  TA PIC X.
               10  TB PIC Z9.
           05  TC PIC X(2).
       01  R.
           05  RX PIC X VALUE "<".
           05  RG.
               49  P TYPE T.
           05  RY PIC X VALUE ">".
       01  Q TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO TA OF TG OF P
           MOVE 7 TO TB OF P
           MOVE "CC" TO TC OF P
           MOVE "Q" TO TA OF Q
           MOVE 42 TO TB OF TG OF Q
           MOVE "DD" TO TC OF Q
           IF R = "<A 7CC>"
               DISPLAY "R  OK"
           ELSE
               DISPLAY "R  ?"
           END-IF
           IF TG OF P = "A 7"
               DISPLAY "TG OK"
           ELSE
               DISPLAY "TG ?"
           END-IF
           IF P = "A 7CC"
               DISPLAY "P  OK"
           ELSE
               DISPLAY "P  ?"
           END-IF
           IF Q = "Q42DD"
               DISPLAY "Q  OK"
           ELSE
               DISPLAY "Q  ?"
           END-IF
           STOP RUN.
