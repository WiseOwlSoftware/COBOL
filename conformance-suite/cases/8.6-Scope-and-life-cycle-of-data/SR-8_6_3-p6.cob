      *>--- conformance-case
      *> id: SR-8_6_3-p6
      *> rules: [SR-8.6.3-p6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.6.3 (SR-8.6.3-p6): "External and internal data items
      *> and file connectors may have either global or local names."
      *> A data item may be GLOBAL, EXTERNAL GLOBAL or local: each
      *> line shows which storage it reaches.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER-F2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-ITEM GLOBAL PIC X(5) VALUE "OUTER".
       01 E-ITEM EXTERNAL GLOBAL PIC X(3).
       01 L-ITEM PIC X(5) VALUE "LOCAL".
       PROCEDURE DIVISION.
           CALL "INNER-F2"
           DISPLAY G-ITEM
           DISPLAY E-ITEM
           DISPLAY L-ITEM
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER-F2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L-ITEM PIC X(5) VALUE "INNER".
       PROCEDURE DIVISION.
           DISPLAY G-ITEM
           DISPLAY L-ITEM
           MOVE "CHGED" TO G-ITEM
           MOVE "EXT" TO E-ITEM
           MOVE "XXXXX" TO L-ITEM
           EXIT PROGRAM.
       END PROGRAM INNER-F2.
       END PROGRAM OUTER-F2.
