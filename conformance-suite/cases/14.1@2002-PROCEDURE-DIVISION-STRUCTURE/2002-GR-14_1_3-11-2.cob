      *>--- conformance-case
      *> id: 2002-GR-14_1_3-11-2
      *> rules: [2002-GR-14.1.3-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.3 GR11: "At all times in the activated element,
      *> references to data-name-1 and to data-name-2 are resolved in
      *> accordance with their description in the linkage section."
      *> Data-name-1 is in 2002-GR-14_1_3-11; here it is data-name-2,
      *> the RETURNING item. The activating program describes it as
      *> four characters, the called one as a number with one decimal
      *> place and a character. 12.3 is written and 1 added to it,
      *> 13.3, which the caller sees as the digits 133.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETDESC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RV PIC X(4) VALUE "????".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "RETDESCS" RETURNING RV
           DISPLAY "CALLER " RV
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETDESCS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC Z9.9.
       LINKAGE SECTION.
       01 R.
          05 R1 PIC 99V9.
          05 R2 PIC X.
       PROCEDURE DIVISION RETURNING R.
       SUB-P.
           MOVE 12.3 TO R1
           ADD 1 TO R1
           MOVE "Z" TO R2
           MOVE R1 TO E1
           DISPLAY "RETURNING ITEM " E1 " " R2
           EXIT PROGRAM.
       END PROGRAM RETDESCS.
       END PROGRAM RETDESC.
