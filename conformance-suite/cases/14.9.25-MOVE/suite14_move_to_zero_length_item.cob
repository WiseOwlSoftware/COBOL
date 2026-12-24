      *>--- conformance-case
      *> id: suite14_move_to_zero_length_item
      *> rules: [2002-GR-14.8.24.3-1, 2014-GR-14.9.24.3-1,
      *>    GR-14.9.25.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.24.3 GR1 (§2002:14.8.24.3 GR1, §2023:14.9.25.4
      *> GR1): "If identifier-2 is a zero-length item, the MOVE
      *> statement leaves identifier-2 unchanged."
      *> LG is a group with no occurrence while its counter is 0, and
      *> it stands on the storage of W, whose five characters the
      *> calling program displays: the MOVE to LG writes none of them.
      *> The second receiver of the same MOVE takes the value. With the
      *> counter at 2 the MOVE writes two.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WE5291B8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(5) VALUE "abcde".
       01  N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W14MZL" USING W N
           DISPLAY W
           MOVE 2 TO N
           CALL "W14MZL" USING W N
           DISPLAY W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W14MZL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAKER PIC X(3).
       LINKAGE SECTION.
       01  LG.
           02  E PIC X OCCURS 0 TO 5 TIMES DEPENDING ON LN.
       01  LN PIC 9.
       PROCEDURE DIVISION USING LG LN.
       SUB-P.
           MOVE "XYZ" TO LG TAKER
           DISPLAY TAKER
           EXIT PROGRAM.
       END PROGRAM W14MZL.
       END PROGRAM WE5291B8.
