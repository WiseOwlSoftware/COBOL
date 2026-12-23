      *>--- conformance-case
      *> id: GR-8_1_2-p13-3
      *> rules: [GR-8.1.2-p10, GR-8.1.2-p13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.1.2: one and only one national coded character value
      *> for each listed COBOL element and for the editing symbol E
      *> (DOC-A.1-32). The .out holds the documented values.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05O3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NC   PIC N.
       01 W-C    PIC X.
       01 W-L    PIC X(6).
       01 W-O    PIC 9(3).
       01 W-NF   PIC N(3).
       01 W-NEG  PIC S99 VALUE -12.
       01 N-B0   PIC 9B09 USAGE NATIONAL.
       01 N-CR   PIC 99CR USAGE NATIONAL.
       01 E-FLT  PIC +9.9E+99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE SPACE TO W-NC. MOVE "NSPACE" TO W-L. PERFORM SHOW-N.
           MOVE QUOTE TO W-NC. MOVE "NQUOTE" TO W-L. PERFORM SHOW-N.
           MOVE ZERO TO W-NC.  MOVE "NZERO" TO W-L.  PERFORM SHOW-N.
           MOVE N"A" TO W-NF.
           MOVE W-NF(2:1) TO W-NC. MOVE "NFILL" TO W-L. PERFORM SHOW-N.
           MOVE 12 TO N-B0.
           MOVE N-B0(2:1) TO W-NC. MOVE "NB" TO W-L. PERFORM SHOW-N.
           MOVE N-B0(3:1) TO W-NC. MOVE "N0" TO W-L. PERFORM SHOW-N.
           MOVE W-NEG TO N-CR.
           MOVE N-CR(3:1) TO W-NC. MOVE "NC" TO W-L. PERFORM SHOW-N.
           MOVE N-CR(4:1) TO W-NC. MOVE "NR" TO W-L. PERFORM SHOW-N.
           MOVE 15 TO E-FLT.
           MOVE E-FLT(5:1) TO W-C. MOVE "E" TO W-L.
           MOVE FUNCTION ORD(W-C) TO W-O.
           DISPLAY W-L "=" W-O.
           STOP RUN.
       SHOW-N.
           MOVE FUNCTION ORD(W-NC) TO W-O.
           DISPLAY W-L "=" W-O.
