      *>--- conformance-case
      *> id: 2014-GR-14_9_46_3-6
      *> rules: [2014-GR-14.9.46.3-6]
      *> accept: [2014]
      *> requires: [2014-A.4.11, 2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.46.3 GR6. Run 1: a fatal exception condition
      *> other than EC-DATA-INCOMPATIBLE (EC-BOUND-SUBSCRIPT, the
      *> subscript of a DESTINATION identifier) ends the VALIDATE
      *> statement in stage two: the later DESTINATION move and
      *> stage five are not done, so OUT-2 and ST keep their dots.
      *> Run 2: the nonfatal EC-VALIDATE-FORMAT is processed and
      *> execution goes on, so ST gets E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VFATAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IDX    PIC 9 VALUE 5.
       01  TAB.
           05  OUT-E  PIC X OCCURS 3 VALUE ".".
       01  OUT-2  PIC X VALUE ".".
       01  REC.
           05  A  PIC X VALUE "A" DESTINATION IS OUT-E (IDX).
           05  B  PIC X VALUE "B" DESTINATION IS OUT-2.
           05  C  PIC 99.
       01  ST     PIC X VALUE "." VALIDATE-STATUS "E" WHEN ERROR FOR C.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-B SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D-BP.
           DISPLAY "  EC-BOUND-SUBSCRIPT"
           RESUME AT NEXT STATEMENT.
       D-V SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-VP.
           DISPLAY "  EC-VALIDATE-FORMAT".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           >>TURN EC-BOUND-SUBSCRIPT EC-VALIDATE CHECKING ON
           MOVE "XY" TO REC (3:2)
           DISPLAY "1 fatal"
           VALIDATE REC
           DISPLAY "OUT-2=" OUT-2 " ST=" ST
           DISPLAY "2 nonfatal"
           MOVE 1 TO IDX
           VALIDATE REC
           DISPLAY "OUT-2=" OUT-2 " ST=" ST
           STOP RUN.
