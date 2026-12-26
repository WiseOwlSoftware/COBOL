      *>--- conformance-case
      *> id: record_length_item_unaltered_85
      *> rules: [1985-GR-VII.3.8.4-9, 2002-GR-13.16.41.3-12,
      *>    2014-GR-13.18.43.3-12, GR-13.18.43.4-12,
      *>    1985-FMT-VIII.2.3.2, 2002-SR-14.8.33.2-3,
      *>    2014-SR-14.9.33.2-2, SR-14.9.35.3-2]
      *> accept: {from: 85}
      *> requires: [A.3-31, A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2023:13.18.43.4 GR12: "the execution of a DELETE,
      *> RELEASE, REWRITE, START, or WRITE statement or the
      *> unsuccessful execution of a READ or RETURN statement does
      *> not alter the content of the data item referenced by
      *> data-name-1." The rule is §85:VII.3.8.4 GR9,
      *> §2002:13.16.41.3 GR12 and §2014:13.18.43.3 GR12.
      *> L has another value than the size of the record a
      *> statement works on (3) before each statement whose size L
      *> does not give, so a compiler that stores a record size
      *> prints 3 there. The WRITE, REWRITE and RELEASE take their
      *> size from L.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECLENU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "reclenu.dat" ORGANIZATION RELATIVE
               ACCESS MODE DYNAMIC RELATIVE KEY RK FILE STATUS FS.
           SELECT S ASSIGN TO "reclenu.srt".
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 40 DEPENDING ON L.
       01  FR PIC X(40).
       SD  S RECORD IS VARYING IN SIZE FROM 3 TO 40 DEPENDING ON L.
       01  SR.
           05  SK PIC X(3).
           05  FILLER PIC X(37).
       WORKING-STORAGE SECTION.
       01  RK PIC 99.
       01  FS PIC XX.
       01  L PIC 99.
       01  E PIC Z9.
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F.
           PERFORM PUT-P VARYING RK FROM 1 BY 1 UNTIL RK > 3.
           CLOSE F.
           OPEN I-O F.
           MOVE 1 TO RK.
           MOVE "zz" TO FR.
           MOVE 2 TO L.
           REWRITE FR INVALID KEY DISPLAY "NOT REWRITTEN".
           MOVE L TO E.
           DISPLAY "REWRITE " E.
           MOVE 13 TO L.
           MOVE 2 TO RK.
           DELETE F INVALID KEY DISPLAY "NOT DELETED".
           MOVE L TO E.
           DISPLAY "DELETE  " E.
           MOVE 14 TO L.
           MOVE 3 TO RK.
           START F KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "NOT FOUND".
           MOVE L TO E.
           DISPLAY "START   " E.
           MOVE 15 TO L.
           MOVE 2 TO RK.
           READ F INVALID KEY DISPLAY "NO RECORD " FS.
           MOVE L TO E.
           DISPLAY "READ    " E.
           CLOSE F.
           SORT S ON ASCENDING KEY SK
               INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS DRAIN.
           STOP RUN.
       PUT-P.
           MOVE "abc" TO FR.
           MOVE 3 TO L.
           WRITE FR INVALID KEY DISPLAY "NOT WRITTEN".
           MOVE L TO E.
           DISPLAY "WRITE   " E.
       FEED SECTION.
       FEED-P.
           MOVE "abcdef" TO SR.
           MOVE 6 TO L.
           RELEASE SR.
           MOVE L TO E.
           DISPLAY "RELEASE " E.
       DRAIN SECTION.
       DRAIN-P.
           RETURN S AT END DISPLAY "NO RECORD".
           MOVE 17 TO L.
           RETURN S AT END DISPLAY "END".
           MOVE L TO E.
           DISPLAY "RETURN  " E.
