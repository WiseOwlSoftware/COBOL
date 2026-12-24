      *>--- conformance-case
      *> id: pb7897_status_for_the_renamed_items
      *> rules: [SR-13.18.62.3-4, 2002-SR-13.16.60.2-3,
      *>    2014-SR-13.18.62.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7897. The control of
      *> pb7897-status-for-a-renames-entry: the same record, with the
      *> VALIDATE-STATUS clause naming the operand of VALIDATE and the
      *> items subordinate to it.
      *> DERIVATION: B holds a letter, which its PICTURE does not
      *> allow, so B is in error and A is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7897B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9.
          05 B PIC 9.
       66 R RENAMES A THRU B.
       01 M1 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR A.
       01 M2 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "1X" TO REC
           VALIDATE REC
           DISPLAY "[" M1 M2 "] [" R "]"
           STOP RUN.
