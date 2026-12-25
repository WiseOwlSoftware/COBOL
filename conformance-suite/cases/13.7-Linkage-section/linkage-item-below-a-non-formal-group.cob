      *>--- conformance-case
      *> id: linkage-item-below-a-non-formal-group
      *> rules: [SR-13.7.3-4, 2014-SR-13.7.2-4, 2002-SR-13.6.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: linkage-item-below-a-non-formal-group-control
      *> source-format: fixed
      *>---
      *> §2023:13.7.3 SR4 (§2014:13.7.2 SR4, §2002:13.6.2 SR4): an item
      *> of the linkage section "may be referenced within the procedure
      *> division of that source element if, and only if, it satisfies
      *> one of the following conditions": b) "It is subordinate to an
      *> operand of the USING phrase or the RETURNING phrase of the
      *> procedure division header." L-Z1 is subordinate to L-Z, which
      *> is no operand of the header. Fails if the entries of level 1
      *> alone are looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28LZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(2) VALUE "PQ".
       01  Z PIC X(2) VALUE "YZ".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "M28LZC" USING A
           DISPLAY Z
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28LZC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A PIC X(2).
       01  L-Z.
           05  L-Z1 PIC X(2).
       PROCEDURE DIVISION USING L-A.
       SUB-P.
<<         MOVE "AB" TO L-Z1
           EXIT PROGRAM.
       END PROGRAM M28LZC.
       END PROGRAM M28LZ.
