      *>--- conformance-case
      *> id: suite14_local_and_linkage_records_internal
      *> rules: [GR-8.6.3-p5, 2002-GR-8.6.2-p5, 2014-GR-8.6.2-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.6.2 p5: "Records, subordinate data items, and various
      *> associated control information described in the
      *> local-storage, linkage, report, and screen sections are
      *> always internal."
      *> An internal item's storage is associated only with the module
      *> that describes it (§2014:8.6.2 p8), so two programs that
      *> describe a record of one name have two records. REC is
      *> described in the local-storage section of both programs, and
      *> LK in the working-storage of the first and the linkage
      *> section of the second. The second program writes its own REC
      *> and, through LK, the argument it was given; the first
      *> program's REC and LK keep their values.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14INTRN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LK PIC X(5) VALUE "FIRST".
       01 ARG PIC X(5) VALUE "GIVEN".
       LOCAL-STORAGE SECTION.
       01 REC PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14INTR2" USING ARG
           DISPLAY "REC " REC
           DISPLAY "LK " LK
           DISPLAY "ARG " ARG
           STOP RUN.
       END PROGRAM S14INTRN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14INTR2.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 REC PIC X(5) VALUE "INNER".
       LINKAGE SECTION.
       01 LK PIC X(5).
       PROCEDURE DIVISION USING LK.
       MAIN-P.
           DISPLAY "CALLED REC " REC
           DISPLAY "CALLED LK " LK
           MOVE "INSET" TO REC
           MOVE "TAKEN" TO LK
           EXIT PROGRAM.
       END PROGRAM S14INTR2.
