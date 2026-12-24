      *>--- conformance-case
      *> id: 2002-GR-8_5_3-p7
      *> rules: [2002-GR-8.5.3-p7]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.5.3 p7 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCMATCH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T IS TYPEDEF GLOBAL.
          05 TAG PIC X(4).
          05 AMT PIC +9(5).99 LOCALE SIZE 12.
       01 R TYPE REC-T.
       PROCEDURE DIVISION.
           MOVE "ABCD" TO TAG OF R
           CALL "SUBP" USING BY REFERENCE R
           DISPLAY TAG OF R
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P TYPE REC-T.
       PROCEDURE DIVISION USING P.
           DISPLAY TAG OF P
           MOVE "WXYZ" TO TAG OF P
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM LOCMATCH.
