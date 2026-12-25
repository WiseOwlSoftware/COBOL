      *>--- conformance-case
      *> id: any_length_returning_item_of_zero_length
      *> rules: [GR-8.5.4-3, 2014-GR-8.5.4-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.5.4 (3), §2014:8.5.4 (3): an ANY LENGTH item that
      *> corresponds to an argument or returning item that is a
      *> zero-length item is a zero-length item.
      *> The group G has 3 occurrences, then 0, so the formal
      *> parameter AL of ALFIX has the length 3, then 0. ALFIX names
      *> AL as the returning item of a CALL, and the returning item R
      *> of ALRET, also ANY LENGTH, has the length of AL.
      *> Fails if R has the length 1 of its PICTURE, or a length that
      *> does not follow AL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       01  G.
           05 E PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       P1.
           MOVE 3 TO N
           MOVE "ABC" TO G
           CALL "ALFIX" AS NESTED USING BY CONTENT G
           MOVE 0 TO N
           CALL "ALFIX" AS NESTED USING BY CONTENT G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALFIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC Z9.
       LINKAGE SECTION.
       01  AL PIC X ANY LENGTH.
       PROCEDURE DIVISION USING AL.
       P2.
           MOVE FUNCTION LENGTH (AL) TO W
           DISPLAY "ARGUMENT  " W
           CALL "ALRET" AS NESTED RETURNING AL
           DISPLAY "AL [" AL "]"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALRET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC Z9.
       LINKAGE SECTION.
       01  R PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING R.
       P3.
           MOVE FUNCTION LENGTH (R) TO W
           DISPLAY "RETURNING " W
           MOVE "XYZXYZ" TO R
           GOBACK.
       END PROGRAM ALRET.
       END PROGRAM ALFIX.
       END PROGRAM ALMAIN.
