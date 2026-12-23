      *>--- conformance-case
      *> id: GR-8_4_6_2_3-p1
      *> rules: [GR-8.4.6.2.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.3: the contained program uses the GLOBAL index-name,
      *> constant-name and type-name of the outer program, not the local ones
      *> of the program between them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GLOBAL. 05 T PIC X OCCURS 3 INDEXED IX.
       01 KK CONSTANT GLOBAL "OUT".
       01 TT TYPEDEF GLOBAL PIC X(3) VALUE "OUT".
       PROCEDURE DIVISION.
       M.
           MOVE "ABC" TO G. SET IX TO 2.
           CALL "MID".
           DISPLAY T (IX).
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H. 05 U PIC X OCCURS 3 INDEXED IX.
       01 KK CONSTANT "MIDDLE".
       01 TT TYPEDEF PIC X(6) VALUE "MIDDLE".
       01 V TYPE TT.
       PROCEDURE DIVISION.
       M.
           SET IX TO 1. MOVE "XYZ" TO H.
           DISPLAY U (IX) KK V.
           CALL "DEEP".
           DISPLAY U (IX).
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V TYPE TT.
       PROCEDURE DIVISION.
       M.
           DISPLAY T (IX) KK V.
           SET IX UP BY 1.
           EXIT PROGRAM.
       END PROGRAM DEEP.
       END PROGRAM MID.
       END PROGRAM OUTP.
