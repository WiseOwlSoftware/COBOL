      *>--- conformance-case
      *> id: odo_object_named_by_the_nearest_program
      *> rules: [2014-GR-8.4.4-p5, 2014-GR-8.4.5.1-3, GR-8.4.5-p5,
      *>    GR-8.4.6.2.1-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:8.4.4: the rules that find the item a name stands for
      *> apply also to the explicit identification in the data
      *> division.
      *> The DEPENDING ON phrase of ODNOWN names its own N, 3, and
      *> not the global N of the containing program, 2; ODNGLO has no
      *> N, so the phrase there names the global one. The length of
      *> the group is that of its occurrences in effect.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODNOUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2 GLOBAL.
       PROCEDURE DIVISION.
       M-P.
           CALL "ODNOWN"
           CALL "ODNGLO"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODNOWN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       01 G.
          05 T PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       01 L PIC 9.
       PROCEDURE DIVISION.
       M-P.
           MOVE FUNCTION LENGTH (G) TO L
           IF L = 3
               DISPLAY "OWN N"
           ELSE
               DISPLAY "OTHER N"
           END-IF
           EXIT PROGRAM.
       END PROGRAM ODNOWN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODNGLO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       01 L PIC 9.
       PROCEDURE DIVISION.
       M-P.
           MOVE FUNCTION LENGTH (G) TO L
           IF L = 2
               DISPLAY "GLOBAL N"
           ELSE
               DISPLAY "OTHER N"
           END-IF
           EXIT PROGRAM.
       END PROGRAM ODNGLO.
       END PROGRAM ODNOUT.
