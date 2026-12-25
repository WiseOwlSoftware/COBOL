      *>--- conformance-case
      *> id: set-condition-name-of-a-group-of-no-occurrence
      *> rules: [GR-14.9.39.4-6, GR-14.9.39.4-7, 2014-GR-14.9.35.3-6,
      *>    2014-GR-14.9.35.3-7, 2002-GR-14.8.35.3-5, 2002-GR-14.8.35.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR6 and GR7 (§2002:14.8.35.3 GR5 and GR6,
      *> §2014:14.9.35.3 GR6 and GR7): "If the length of the conditional
      *> variable is zero, the SET statement leaves it unchanged."
      *> LG is a group with no occurrence while its counter is 0, and it
      *> stands on the storage of W, whose five characters the calling
      *> program displays: neither SET writes one of them. With the
      *> counter at 2 the group is two characters long, and the SET
      *> writes two.
      *> Fails if a SET writes in the storage of the group of length
      *> zero, or past the length of the group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KZG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(5) VALUE "abcde".
       01  N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "R7KZH" USING W N.
           MOVE 2 TO N.
           CALL "R7KZH" USING W N.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KZH.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LG.
           88  LG-ON VALUE "UVWXY" WHEN SET TO FALSE "PQRST".
           02  E PIC X OCCURS 0 TO 5 TIMES DEPENDING ON LN.
       01  LN PIC 9.
       PROCEDURE DIVISION USING LG LN.
       SUB-P.
           SET LG-ON TO TRUE.
           CALL "R7KZI" USING LG.
           SET LG-ON TO FALSE.
           CALL "R7KZI" USING LG.
           GOBACK.
       END PROGRAM R7KZH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KZI COMMON.
       DATA DIVISION.
       LINKAGE SECTION.
       01  W5 PIC X(5).
       PROCEDURE DIVISION USING W5.
       SHOW-P.
           DISPLAY W5.
           GOBACK.
       END PROGRAM R7KZI.
       END PROGRAM R7KZG.
