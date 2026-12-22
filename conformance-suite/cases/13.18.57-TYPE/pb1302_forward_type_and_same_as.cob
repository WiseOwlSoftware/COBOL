*>--- conformance-case
*> id: pb1302_forward_type_and_same_as
*> rules: [GR-13.18.57.4-1]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB1302 - each type declaration is completed as a declaration,
      *>   so a TYPE clause naming a LATER declaration, and a SAME AS naming a
      *>   later entry, expand whatever order the entries are written in.
      *> §2002:13.16.55.3 GR1 (§2023:13.18.57.4 GR1) puts the declaration in
      *>   place of the clause, whichever is written first; only a circular
      *>   reference has nothing to put there, and none is here.
      *> Expected: PQS/UVW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1302FWD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF.
          05 A TYPE T2.
          05 A2 PIC X.
       01 T2 TYPEDEF.
          05 B PIC X(2).
       01 R TYPE T1.
       01 G.
          05 GX PIC X.
          05 GY SAME AS H.
       01 H PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "PQ" TO B OF A OF R
           MOVE "S" TO A2 OF R
           MOVE "UVW" TO GY
           DISPLAY R "/" GY
           STOP RUN.
