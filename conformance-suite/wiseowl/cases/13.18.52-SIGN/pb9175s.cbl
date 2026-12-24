       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9175S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(3).
       PROCEDURE DIVISION USING A.
       P1.
           DISPLAY "WRONG " A
           MOVE -34 TO A.
       P2.
           EXIT PROGRAM.
