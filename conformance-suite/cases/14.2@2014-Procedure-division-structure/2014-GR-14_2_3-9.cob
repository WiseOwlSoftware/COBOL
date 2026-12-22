      *>--- conformance-case
      *> id: 2014-GR-14_2_3-9
      *> rules: [2014-GR-14.2.3-9]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.2.3 GR9 (Procedure division structure). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-GR-14.2.3-9: variable-occurrence argument and formal
      *> on a CALL with no prototype
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 OG.
          05 O1 PIC X(2).
          05 OT PIC X OCCURS 1 TO 5 DEPENDING ON N.
       01 IG.
          05 INN PIC 9.
          05 IT PIC X OCCURS 1 TO 5 DEPENDING ON INN.
       PROCEDURE DIVISION.
           MOVE 5 TO N MOVE "abcdefg" TO OG MOVE 2 TO N.
           MOVE "5abcde" TO IG MOVE 2 TO INN.
           CALL "SA7" USING BY REFERENCE OG.
           MOVE 5 TO N DISPLAY "OG=" OG MOVE 2 TO N.
           MOVE 5 TO N MOVE "abcdefg" TO OG MOVE 2 TO N.
           MOVE "5abcde" TO IG MOVE 2 TO INN.
           CALL "SA7" USING BY CONTENT OG.
           MOVE 5 TO N DISPLAY "OG=" OG MOVE 2 TO N.
           CALL "SA6" USING BY REFERENCE IG.
           MOVE 5 TO N MOVE "abcdefg" TO OG MOVE 2 TO N.
           MOVE "5abcde" TO IG MOVE 2 TO INN.
           CALL "SA6" USING BY CONTENT IG.
           MOVE 5 TO N MOVE "abcdefg" TO OG MOVE 2 TO N.
           MOVE "5abcde" TO IG MOVE 2 TO INN.
           CALL "SAO" USING BY CONTENT IG.
           MOVE 5 TO INN DISPLAY "IG=" IG.
           MOVE 5 TO N MOVE "abcdefg" TO OG MOVE 2 TO N.
           MOVE "5abcde" TO IG MOVE 2 TO INN.
           CALL "SAO" USING BY REFERENCE IG.
           DISPLAY "IG=" IG.
           STOP RUN.
       END PROGRAM ODX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SA7.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(7).
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "A[" L "]".
           MOVE "1234567" TO L.
           GOBACK.
       END PROGRAM SA7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SA6.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(6).
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "I[" L "]".
           MOVE "987654" TO L.
           GOBACK.
       END PROGRAM SA6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 LN PIC 9.
          05 LT PIC X OCCURS 1 TO 5 DEPENDING ON LN.
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "D1[" L "]".
           MOVE 5 TO LN.
           DISPLAY "D5[" L "]".
           GOBACK.
       END PROGRAM SAO.
