      *>--- conformance-case
      *> id: 2014-GR-14_2_3-9
      *> rules: [2014-GR-14.2.3-9]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:14.2.3 GR9 (Procedure division structure). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-GR-14.2.3-9: variable-occurrence argument and formal
      *> on a CALL with no prototype
      *> By reference the maximum length is used: SR7 stores 7
      *> characters, though the count is 2. By content the argument
      *> is a sending item of the length its count gives, padded with
      *> spaces. No element above the count is read, for its content
      *> is undefined (§2014:13.18.38.3 GR7).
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
           CALL "SR7" USING BY REFERENCE OG.
           DISPLAY "OG=" OG.
           MOVE 5 TO N MOVE "abcdefg" TO OG MOVE 2 TO N.
           CALL "SA7" USING BY CONTENT OG.
           DISPLAY "OG=" OG.
           MOVE "5abcde" TO IG MOVE 2 TO INN.
           CALL "SR6" USING BY REFERENCE IG.
           MOVE "5abcde" TO IG MOVE 2 TO INN.
           CALL "SA6" USING BY CONTENT IG.
           MOVE "5abcde" TO IG MOVE 2 TO INN.
           CALL "SAO" USING BY CONTENT IG.
           DISPLAY "IG=" IG.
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
       PROGRAM-ID. SR7.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(7).
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "A[" L (1:4) "]".
           MOVE "1234567" TO L.
           DISPLAY "A[" L "]".
           GOBACK.
       END PROGRAM SR7.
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
       PROGRAM-ID. SR6.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(6).
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "I[" L (1:3) "]".
           MOVE "987654" TO L.
           DISPLAY "I[" L "]".
           GOBACK.
       END PROGRAM SR6.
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
           MOVE "5vwxyz" TO L.
           DISPLAY "D5[" L "]".
           GOBACK.
       END PROGRAM SAO.
