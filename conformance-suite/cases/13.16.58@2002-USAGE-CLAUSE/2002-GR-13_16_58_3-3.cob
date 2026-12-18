      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-3
      *> rules: [2002-GR-13.16.58.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.3 GR3 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAB-GRP.
           05  TAB-EL PIC X OCCURS 5 TIMES INDEXED BY X1.
       01  PTR-ITEM  USAGE POINTER.
       01  IDX-ITEM  USAGE INDEX.
       01  NUM-ITEM  PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET PTR-ITEM TO NULL
           SET X1 TO 3
           SET IDX-ITEM TO X1
           VALIDATE PTR-ITEM
           VALIDATE IDX-ITEM
           IF PTR-ITEM = NULL
               DISPLAY "PTR NULL"
           ELSE
               DISPLAY "PTR CHANGED"
           END-IF
           SET X1 TO 1
           SET X1 TO IDX-ITEM
           SET NUM-ITEM TO X1
           DISPLAY "IDX " NUM-ITEM
           STOP RUN.
