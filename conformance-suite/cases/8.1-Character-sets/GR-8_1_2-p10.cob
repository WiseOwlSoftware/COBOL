      *>--- conformance-case
      *> id: GR-8_1_2-p10
      *> rules: [GR-8.1.2-p10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.1.2: the implementor specifies one and only one
      *> alphanumeric coded character value for each listed COBOL
      *> element (DOC-A.1-32). The .out holds the documented values.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-C    PIC X.
       01 W-L    PIC X(6).
       01 W-O    PIC 9(3).
       01 W-FILL PIC X(4).
       01 W-NEG  PIC S99 VALUE -12.
       01 W-M5   PIC S9  VALUE -5.
       01 E-B    PIC 9B9.
       01 E-Z    PIC 909.
       01 E-SUP  PIC Z9.
       01 E-CR   PIC 99CR.
       01 E-DB   PIC 99DB.
       01 E-MIN  PIC -99.
       01 E-PLS  PIC +99.
       01 E-AST  PIC *99.
       01 E-SL   PIC 9/9.
       01 E-CM   PIC 9,999.
       01 E-PT   PIC 9.9.
       01 E-CUR  PIC $99.
       01  W-O-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE SPACE TO W-C.  MOVE "SPACE" TO W-L. PERFORM SHOW.
           MOVE QUOTE TO W-C.  MOVE "QUOTE" TO W-L. PERFORM SHOW.
           MOVE ZERO TO W-C.   MOVE "ZERO" TO W-L.  PERFORM SHOW.
           MOVE "A" TO W-FILL.
           MOVE W-FILL(2:1) TO W-C. MOVE "FILL" TO W-L. PERFORM SHOW.
           MOVE 12 TO E-B.
           MOVE E-B(2:1) TO W-C. MOVE "B" TO W-L. PERFORM SHOW.
           MOVE 19 TO E-Z.
           MOVE E-Z(2:1) TO W-C. MOVE "0" TO W-L. PERFORM SHOW.
           MOVE E-Z(3:1) TO W-C. MOVE "DIGIT9" TO W-L. PERFORM SHOW.
           MOVE 5 TO E-SUP.
           MOVE E-SUP(1:1) TO W-C. MOVE "ZSPACE" TO W-L. PERFORM SHOW.
           MOVE W-NEG TO E-CR.
           MOVE E-CR(3:1) TO W-C. MOVE "C" TO W-L. PERFORM SHOW.
           MOVE E-CR(4:1) TO W-C. MOVE "R" TO W-L. PERFORM SHOW.
           MOVE W-NEG TO E-DB.
           MOVE E-DB(3:1) TO W-C. MOVE "D" TO W-L. PERFORM SHOW.
           MOVE E-DB(4:1) TO W-C. MOVE "DB-B" TO W-L. PERFORM SHOW.
           MOVE W-M5 TO E-MIN.
           MOVE E-MIN(1:1) TO W-C. MOVE "MINUS" TO W-L. PERFORM SHOW.
           MOVE 5 TO E-PLS.
           MOVE E-PLS(1:1) TO W-C. MOVE "PLUS" TO W-L. PERFORM SHOW.
           MOVE 5 TO E-AST.
           MOVE E-AST(1:1) TO W-C. MOVE "STAR" TO W-L. PERFORM SHOW.
           MOVE 12 TO E-SL.
           MOVE E-SL(2:1) TO W-C. MOVE "SLASH" TO W-L. PERFORM SHOW.
           MOVE 1234 TO E-CM.
           MOVE E-CM(2:1) TO W-C. MOVE "COMMA" TO W-L. PERFORM SHOW.
           MOVE 1.5 TO E-PT.
           MOVE E-PT(2:1) TO W-C. MOVE "POINT" TO W-L. PERFORM SHOW.
           MOVE 5 TO E-CUR.
           MOVE E-CUR(1:1) TO W-C. MOVE "DOLLAR" TO W-L. PERFORM SHOW.
           STOP RUN.
       SHOW.
           COMPUTE W-O = FUNCTION ORD(W-C).
           MOVE W-O TO W-O-E
           DISPLAY W-L "=" W-O-E.
