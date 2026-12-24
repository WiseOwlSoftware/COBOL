      *>--- conformance-case
      *> id: pb8259_move_strong_based_number
      *> rules: [2002-GR-14.8.24.3-2, 2014-GR-14.9.24.3-4, GR-14.9.25.4-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.24.3 GR2, §2014:14.9.24.3 GR4, §2023:14.9.25.4
      *>   GR4: a group move is made with "no conversion of data from
      *>   one form of internal representation to another", so each
      *>   item of the receiver has the sender's value. The two groups
      *>   are of one strong type with a pointer; one is a BASED
      *>   record and the other is not, and a floating-point or index
      *>   item keeps its value both ways (kb/Work PB8259).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8259.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X VALUE "v".
       01 ZT.
          05 ZE PIC X OCCURS 9 INDEXED BY ZI.
       01 Z7 USAGE INDEX.
       01 ST TYPEDEF STRONG.
          05 T OCCURS 2.
             10 P USAGE POINTER.
             10 F USAGE FLOAT-SHORT.
             10 X USAGE INDEX.
             10 L USAGE FLOAT-LONG OCCURS 2.
             10 C PIC S9(4) COMP.
       01 A TYPE ST.
       01 K TYPE ST.
       01 B BASED TYPE ST.
       PROCEDURE DIVISION.
       MAIN-P.
           SET ZI TO 7. SET Z7 TO ZI.
           INITIALIZE A K. ALLOCATE B INITIALIZED.
           SET P OF A (1) TO ADDRESS OF V. SET X OF A (1) TO Z7.
           MOVE 1.5 TO F OF A (1). MOVE 2.25 TO L OF A (1 2).
           MOVE -8 TO C OF A (1).
           MOVE A TO B.
           PERFORM SHOW-B.
           MOVE B TO K.
           MOVE T OF B (1) TO T OF K (2).
           IF F OF K (1) = 1.5 AND L OF K (1 2) = 2.25
              AND X OF K (1) = Z7 AND C OF K (1) = -8
              AND P OF K (1) = P OF A (1) DISPLAY "K1" END-IF.
           IF F OF K (2) = 1.5 AND L OF K (2 2) = 2.25
              AND X OF K (2) = Z7 AND C OF K (2) = -8
              AND P OF K (2) = P OF A (1) DISPLAY "K2" END-IF.
           STOP RUN.
       SHOW-B.
           IF F OF B (1) = 1.5 AND L OF B (1 2) = 2.25
              AND L OF B (1 1) = 0
              AND X OF B (1) = Z7 AND C OF B (1) = -8
              AND P OF B (1) = P OF A (1) DISPLAY "B" END-IF.
