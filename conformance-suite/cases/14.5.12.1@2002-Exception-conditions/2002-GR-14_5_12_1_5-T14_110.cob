      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_110
      *> rules: [2002-GR-14.5.12.1.5-T14.110,
      *>    2014-GR-13.18.43.3-14, 2014-GR-14.6.12.1.5-T14.121, 2002-GR-13.16.41.3-14]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14: EC-SORT-MERGE-RELEASE | Fatal |
      *> RELEASE record too long or too short. The sort file's record
      *> is 5 to 10 characters and the second RELEASE gives 3, so
      *> with checking enabled that condition is raised and its USE
      *> procedure runs; the procedure ends the run unit. A compiler
      *> that releases the short record prints AFTER.
       >>TURN EC-SORT-MERGE-RELEASE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTREL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  S-FILE
           RECORD VARYING IN SIZE FROM 5 TO 10 CHARACTERS
               DEPENDING ON WS-LEN.
       01  S-REC.
           05 S-KEY PIC X(5).
           05 S-REST PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       REL-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-RELEASE.
       REL-ERR-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-PARA.
           SORT S-FILE ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           DISPLAY "END"
           STOP RUN.
       IN-PROC SECTION.
       IN-P.
           MOVE "ABCDEFGHIJ" TO S-REC
           MOVE 7 TO WS-LEN
           RELEASE S-REC
           DISPLAY "7 RELEASED"
           MOVE "ABCDEFGHIJ" TO S-REC
           MOVE 3 TO WS-LEN
           RELEASE S-REC
           DISPLAY "AFTER".
       OUT-PROC SECTION.
       OUT-P.
           RETURN S-FILE AT END CONTINUE END-RETURN.
