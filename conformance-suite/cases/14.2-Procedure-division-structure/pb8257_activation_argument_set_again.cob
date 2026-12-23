      *>--- conformance-case
      *> id: pb8257_activation_argument_set_again
      *> rules: [GR-14.2.3-8, 2014-GR-14.2.3-8, 2002-GR-14.1.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8257. The FROM operand of an AFTER phrase is
      *> evaluated before the loop and again each time the phrase is
      *> set anew, and here it activates a function whose argument is
      *> passed by reference (§2023:14.2.3 GR8). The function adds 1 to
      *> its argument and returns it. The inner range begins at 1 the
      *> first time and at 2 the second time, with the word FUNCTION
      *> and without it.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8257N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 P PIC 9.
       01 N PIC 9.
       PROCEDURE DIVISION USING G RETURNING N.
       F-P.
           ADD 1 TO P.
           MOVE P TO N.
           GOBACK.
       END FUNCTION PB8257N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8257S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8257N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 PIC 9 VALUE 0.
       01 G2.
          05 PIC 9 VALUE 0.
       01 X PIC 9.
       01 Y PIC 9.
       01 PX PIC X.
       01 PY PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING X FROM 1 BY 1 UNTIL X > 2
               AFTER Y FROM FUNCTION PB8257N (G1) BY 1 UNTIL Y > 3
             MOVE X TO PX
             MOVE Y TO PY
             DISPLAY PX PY
           END-PERFORM.
           PERFORM VARYING X FROM 1 BY 1 UNTIL X > 2
               AFTER Y FROM PB8257N (G2) BY 1 UNTIL Y > 3
             MOVE X TO PX
             MOVE Y TO PY
             DISPLAY PX PY
           END-PERFORM.
           STOP RUN.
       END PROGRAM PB8257S.
