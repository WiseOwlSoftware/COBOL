      *>--- conformance-case
      *> id: scope_containing_definition
      *> rules: [GR-8.6.6-p6, GR-10.5-p1, GR-8.6.6-p4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.6.6 and 8.6.1: a contained source unit may reference
      *> the names its containing source units make available.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PS1X3 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PTS IS TYPEDEF USAGE PROGRAM-POINTER TO PS1X3.
       01 L-P TYPE PTS.
       PROCEDURE DIVISION USING L-P.
       END PROGRAM PS1X3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PS2X3 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PTT IS TYPEDEF USAGE PROGRAM-POINTER TO PS2X3.
       01 L-Q TYPE PTT.
       PROCEDURE DIVISION USING L-Q.
       END PROGRAM PS2X3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3121MX3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PS1X3
           PROGRAM PS2X3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTS IS TYPEDEF USAGE PROGRAM-POINTER TO PS1X3.
       01 A TYPE PTS.
       01 PTT IS TYPEDEF USAGE PROGRAM-POINTER TO PS2X3.
       01 B TYPE PTT.
       PROCEDURE DIVISION.
       MAIN-P.
           SET A TO NULL
           SET B TO NULL
           IF A = NULL AND B = NULL
               DISPLAY "MAIN-OK"
           END-IF
           CALL "RSELFX3"
           CALL "NRSELFX3"
           STOP RUN.
       END PROGRAM PB3121MX3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSELFX3 RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       RSELF-P.
           ADD 1 TO N
           IF N < 3
               CALL RSELFX3
           ELSE
               CALL "RINNERX3"
           END-IF
           MOVE N TO N-E
           DISPLAY "N=" N-E
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RINNERX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TO1 IS TYPEDEF USAGE PROGRAM-POINTER TO RSELFX3.
       01 Q TYPE TO1.
       PROCEDURE DIVISION.
       RINNER-P.
           SET Q TO NULL
           IF Q = NULL
               DISPLAY "INNER-NULL"
           END-IF
           GOBACK.
       END PROGRAM RINNERX3.
       END PROGRAM RSELFX3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NRSELFX3.
       PROCEDURE DIVISION.
       NRSELF-P.
           CALL NRSELFX3
               ON EXCEPTION DISPLAY "NR-EXC"
               NOT ON EXCEPTION DISPLAY "NR-CALLED"
           END-CALL
           GOBACK.
       END PROGRAM NRSELFX3.
