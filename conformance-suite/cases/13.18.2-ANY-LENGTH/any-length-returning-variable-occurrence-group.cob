      *>--- conformance-case
      *> id: any-length-returning-variable-occurrence-group
      *> rules: [GR-13.18.2.4-1, 2014-GR-13.18.2.3-1]
      *> accept: {from: 2002}
      *> portable: unverified
      *> source-format: fixed
      *>---
      *> NOT PORTABLE: two texts pull apart where the group has no
      *> occurrence; the reading is the determination D-ALR2.
      *> The returning item R of ALVAR2 is described with ANY LENGTH
      *> and its receiving item is the group G. For an operand that
      *> is a variable-occurrence data item the maximum length is
      *> used (§2023:14.8.3.2, §2014:14.8.2.1, §2002:14.7.2.1), so R
      *> has 5 characters when N is 5 and when N is 0. G then shows
      *> the part that N names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALVAR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       01  G.
           05 E PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO N
           MOVE "ABCDE" TO G
           CALL "ALVAR2" AS NESTED RETURNING G
           DISPLAY "G [" G "]"
           MOVE 0 TO N
           CALL "ALVAR2" AS NESTED RETURNING G
           DISPLAY "G [" G "]"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALVAR2.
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
       END PROGRAM ALVAR2.
       END PROGRAM ALVAR1.
