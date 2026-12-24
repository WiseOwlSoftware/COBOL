      *>--- conformance-case
      *> id: declarative_with_resume_ends_the_merge
      *> rules: [GR-14.6.13.1.2-1]
      *> accept: {from: 2023}
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.2: "A declarative procedure is said to
      *> complete normally if, during execution of the declarative
      *> procedure, none of the following occur: 1) An EXIT PROGRAM,
      *> GOBACK, RESUME, or STOP statement that is specified in this
      *> function, method, or program is executed". 14.9.24.4 12) b)
      *> gives what follows from it: "If an exception condition exists
      *> as a result of this implicit WRITE statement and there is an
      *> applicable USE procedure that completes normally, the MERGE
      *> continues execution, otherwise the MERGE statement is
      *> terminated." The merged records are A, A, B, B and the GIVING
      *> file is indexed by the whole record, so the second A and the
      *> second B give the invalid key condition (I-O status 2x). The
      *> USE procedure of PLAIN-FILE runs to its end: the MERGE goes on
      *> and the procedure runs for B also. That of RESUME-FILE
      *> executes RESUME: the MERGE statement ends after the first one.
      *> Fails if RESUME counts as normal completion (USE RESUME prints
      *> twice) or if a procedure without one of the statements does
      *> not (USE PLAIN prints once).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NORMCOMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-1 ASSIGN TO "NORMC1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-2 ASSIGN TO "NORMC2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT PLAIN-FILE ASSIGN TO "NORMC3.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PLAIN-KEY
               FILE STATUS IS PLAIN-FS.
           SELECT RESUME-FILE ASSIGN TO "NORMC4.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS RESUME-KEY
               FILE STATUS IS RESUME-FS.
           SELECT M-FILE ASSIGN TO "NORMC5.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  IN-1.
       01  IN-1-REC      PIC X.
       FD  IN-2.
       01  IN-2-REC      PIC X.
       FD  PLAIN-FILE.
       01  PLAIN-REC.
           05  PLAIN-KEY PIC X.
       FD  RESUME-FILE.
       01  RESUME-REC.
           05  RESUME-KEY PIC X.
       SD  M-FILE.
       01  M-REC.
           05  M-KEY     PIC X.
       WORKING-STORAGE SECTION.
       01  PLAIN-FS      PIC XX VALUE "--".
       01  RESUME-FS     PIC XX VALUE "--".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON PLAIN-FILE.
       D1-P.
           DISPLAY "USE PLAIN " PLAIN-FS (1:1).
       D2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RESUME-FILE.
       D2-P.
           DISPLAY "USE RESUME " RESUME-FS (1:1)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT IN-1 IN-2
           MOVE "A" TO IN-1-REC
           WRITE IN-1-REC
           MOVE "A" TO IN-2-REC
           WRITE IN-2-REC
           MOVE "B" TO IN-1-REC
           WRITE IN-1-REC
           MOVE "B" TO IN-2-REC
           WRITE IN-2-REC
           CLOSE IN-1 IN-2
           MERGE M-FILE ON ASCENDING KEY M-KEY
               COLLATING SEQUENCE IS ISO-SEQ
               USING IN-1 IN-2
               GIVING PLAIN-FILE
           DISPLAY "AFTER PLAIN"
           MERGE M-FILE ON ASCENDING KEY M-KEY
               COLLATING SEQUENCE IS ISO-SEQ
               USING IN-1 IN-2
               GIVING RESUME-FILE
           DISPLAY "AFTER RESUME"
           STOP RUN.
