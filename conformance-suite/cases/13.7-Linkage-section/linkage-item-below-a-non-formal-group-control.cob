      *>--- conformance-case
      *> id: linkage-item-below-a-non-formal-group-control
      *> rules: [SR-13.7.3-4, 2014-SR-13.7.2-4, 2002-SR-13.6.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of linkage-item-below-a-non-formal-group: L-Z is
      *> an operand of the header too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28LK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(2) VALUE "PQ".
       01  Z PIC X(2) VALUE "YZ".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "M28LKC" USING A Z
           DISPLAY Z
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28LKC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A PIC X(2).
       01  L-Z.
           05  L-Z1 PIC X(2).
       PROCEDURE DIVISION USING L-A L-Z.
       SUB-P.
           MOVE "AB" TO L-Z1
           EXIT PROGRAM.
       END PROGRAM M28LKC.
       END PROGRAM M28LK.
