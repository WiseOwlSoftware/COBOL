      *>--- conformance-case
      *> id: pb7693_file_status_based_null_address
      *> rules: [GR-13.18.5.4-2, GR-13.18.5.4-3, 2014-GR-13.18.5.3-3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7693. §2002:13.16.5.3 GR3 (§2014:13.18.5.3 GR3) -
      *> "If the subject of the entry or any item subordinate to it is
      *> referenced directly or indirectly while its address is NULL,
      *> the EC-DATA-PTR-NULL exception condition is set to exist." The
      *> address begins NULL (GR2), so the OPEN that updates FS-B
      *> raises it and the declarative is entered. The declarative
      *> gives FS-B an address and resumes, and the next OPEN stores
      *> '05' (an absent optional file) in S1. S1 is still "??" at the
      *> first DISPLAY: no status was stored in it.
       >>TURN EC-DATA-PTR-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7693BN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb7693bn.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS-B.
           SELECT OPTIONAL F2 ASSIGN TO "pb7693bo.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS-B.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       FD F2.
       01 R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS-B PIC XX BASED.
       01 S1 PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-NULL SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-PTR-NULL.
       D-NULL-1.
           DISPLAY "DECLARATIVE " FUNCTION EXCEPTION-STATUS.
           SET ADDRESS OF FS-B TO ADDRESS OF S1.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN.
           OPEN OUTPUT F1.
           DISPLAY "NULL [" S1 "]".
           OPEN INPUT F2.
           DISPLAY "SET [" S1 "]".
           STOP RUN.
