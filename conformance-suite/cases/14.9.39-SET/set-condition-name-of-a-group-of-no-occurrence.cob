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
      *> stands on the storage of W. The called program does one SET
      *> statement and W is displayed after it: the five characters of W
      *> are those of its VALUE clause after the SET TO TRUE and after
      *> the SET TO FALSE. The occurrences of LG above the counter are
      *> undefined (§2023:13.18.38.4 GR7), so LG is not displayed.
      *> With the counter at 5 the group is five characters long, and
      *> each SET stores its literal in W: the called program does reach
      *> the storage of W.
      *> With the counter at 2 the group is two characters long: "only
      *> that part of the table area that is specified by the value of
      *> the data item referenced by data-name-1" is used
      *> (§2023:13.18.38.4 GR8a, §2002:13.16.36.3 GR8a), so a SET stores the first two characters
      *> of its literal, and the other three of W stay "cde".
      *> Fails if a SET writes in the storage of the group of length
      *> zero, or beyond the current length of the group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KZG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(5) VALUE "abcde".
       01  N PIC 9 VALUE 0.
       01  P PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "T" TO P.
           CALL "R7KZH" USING W N P.
           DISPLAY "0 TRUE  " W.
           MOVE "F" TO P.
           CALL "R7KZH" USING W N P.
           DISPLAY "0 FALSE " W.
           MOVE 5 TO N.
           MOVE "T" TO P.
           CALL "R7KZH" USING W N P.
           DISPLAY "5 TRUE  " W.
           MOVE "F" TO P.
           CALL "R7KZH" USING W N P.
           DISPLAY "5 FALSE " W.
           MOVE 2 TO N.
           MOVE "abcde" TO W.
           MOVE "T" TO P.
           CALL "R7KZH" USING W N P.
           DISPLAY "2 TRUE  " W.
           MOVE "abcde" TO W.
           MOVE "F" TO P.
           CALL "R7KZH" USING W N P.
           DISPLAY "2 FALSE " W.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KZH.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LG.
           88  LG-ON VALUE "UVWXY" WHEN SET TO FALSE "PQRST".
           02  E PIC X OCCURS 0 TO 5 TIMES DEPENDING ON LN.
       01  LN PIC 9.
       01  LP PIC X.
       PROCEDURE DIVISION USING LG LN LP.
       SUB-P.
           IF LP = "T"
               SET LG-ON TO TRUE
           ELSE
               SET LG-ON TO FALSE
           END-IF.
           GOBACK.
       END PROGRAM R7KZH.
       END PROGRAM R7KZG.
