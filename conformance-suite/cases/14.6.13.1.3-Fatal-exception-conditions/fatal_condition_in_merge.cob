      *>--- conformance-case
      *> id: fatal_condition_in_merge
      *> rules: [GR-14.6.13.1.3-2]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.3 2): "If the executed statement is a MERGE or
      *> SORT statement, then the rules for those statements apply."
      *> The fatal condition of each MERGE here is
      *> EC-SORT-MERGE-FILE-OPEN (Table 13): IN-1 is open when the
      *> statement starts. The rule of MERGE for it is 14.9.24.4 7):
      *> "the file connectors referenced by file-name-2 and file-name-3
      *> shall not be in the open mode, otherwise the
      *> EC-SORT-MERGE-FILE-OPEN exception condition is set to exist
      *> and the execution of the MERGE statement terminates." So the
      *> MERGE ends, not the run unit: no output procedure is entered
      *> and the statement after MERGE runs. No implicit OPEN is
      *> executed, so no I-O status is concerned.
      *> MRGFATAL has no USE statement for the condition; MRGUSE has
      *> one, whose procedure completes normally (14.9.49.4 7) a):
      *> "If the USE statement was invoked from a MERGE or a SORT
      *> statement, the rules for those statements are followed").
      *> It displays nothing.
      *> Fails if 14.6.13.1.3 7) is applied to the first MERGE or
      *> 14.6.13.1.3 5) to the second: the run unit then ends there.
       >>TURN EC-SORT-MERGE-FILE-OPEN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGFATAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-1 ASSIGN TO "MRGF1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-2 ASSIGN TO "MRGF2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT M-FILE ASSIGN TO "MRGF3.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  IN-1.
       01  IN-1-REC  PIC X(3).
       FD  IN-2.
       01  IN-2-REC  PIC X(3).
       SD  M-FILE.
       01  M-REC     PIC X(3).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT IN-1 IN-2
           MOVE "AAA" TO IN-1-REC
           WRITE IN-1-REC
           MOVE "BBB" TO IN-2-REC
           WRITE IN-2-REC
           CLOSE IN-1 IN-2
           OPEN INPUT IN-1
           MERGE M-FILE ON ASCENDING KEY M-REC
               COLLATING SEQUENCE IS ISO-SEQ
               USING IN-1 IN-2
               OUTPUT PROCEDURE IS OUT-P
           DISPLAY "AFTER MERGE 1 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           CLOSE IN-1
           CALL "MRGUSE"
           DISPLAY "END"
           STOP RUN.
       OUT-P.
           DISPLAY "OUTPUT PROCEDURE 1".
       END PROGRAM MRGFATAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGUSE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-1 ASSIGN TO "MRGF1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-2 ASSIGN TO "MRGF2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT M-FILE ASSIGN TO "MRGF3.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  IN-1.
       01  IN-1-REC  PIC X(3).
       FD  IN-2.
       01  IN-2-REC  PIC X(3).
       SD  M-FILE.
       01  M-REC     PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-FILE-OPEN.
       D1-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN INPUT IN-1
           MERGE M-FILE ON ASCENDING KEY M-REC
               COLLATING SEQUENCE IS ISO-SEQ
               USING IN-1 IN-2
               OUTPUT PROCEDURE IS OUT-P
           DISPLAY "AFTER MERGE 2 "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           CLOSE IN-1
           GOBACK.
       OUT-P.
           DISPLAY "OUTPUT PROCEDURE 2".
       END PROGRAM MRGUSE.
