      *>--- conformance-case
      *> id: 2014-GR-9_1_12_6-5
      *> rules: [2014-GR-9.1.12.6-5, 2014-GR-13.18.51.3-1,
      *>    2014-GR-13.18.51.3-4, GR-13.18.51.4-1, GR-9.1.13.7-5]
      *> accept: {from: 2014}
      *> requires: [A.3-27, A.4.8, A.4.12, A.4.13]
      *> source-format: fixed
      *>---
      *> §2014:9.1.12.6 GR5: "I-O status = 45. Record identification
      *> failure. The input-output statement was unsuccessful because
      *> no record description entry was selected for processing with
      *> the FORMAT clause or the CODE-SET clause."
      *> The file FC has a CODE-SET clause and the file FW a FORMAT
      *> clause. Each has two record descriptions with SELECT WHEN, for
      *> the keys A and B, and "any SELECT WHEN clauses of associated
      *> record description entries are evaluated for READ statements,
      *> for REWRITE statements with the FILE phrase, and for WRITE
      *> statements with the FILE phrase" (§2014:13.18.51.3 GR1). A
      *> record with the key A selects the first description, status
      *> 00. A record with the key Z selects none, status 45, for the
      *> READ of FC and for the WRITE FILE of FW. The records of FC are
      *> written through FP, a file of the same attributes with one
      *> record description.
      *> Status 45 is critical, so the USE procedure takes it and
      *> resumes at the next statement; it runs once for each file.
      *> Fails if a description is taken though its condition is false,
      *> or if the failure is told by another status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CS45.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-S1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FP ASSIGN TO "cs45.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FC ASSIGN TO "cs45.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS CS.
           SELECT FW ASSIGN TO "cs45w.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS WS.
       DATA DIVISION.
       FILE SECTION.
       FD FP CODE-SET IS A-S1.
       01 PR PIC X(4).
       FD FC CODE-SET IS A-S1.
       01 C-A SELECT WHEN C-IS-A.
           05 C-A-KEY PIC X.
              88 C-IS-A VALUE "A".
           05 C-A-TXT PIC X(3).
       01 C-B SELECT WHEN C-IS-B.
           05 C-B-KEY PIC X.
              88 C-IS-B VALUE "B".
           05 C-B-TXT PIC X(3).
       FD FW FORMAT CHARACTER DATA
           RECORD IS VARYING IN SIZE FROM 4 TO 5 CHARACTERS.
       01 W-A SELECT WHEN W-IS-A.
           05 W-A-KEY PIC X.
              88 W-IS-A VALUE "A".
           05 W-A-TXT PIC X(3).
       01 W-B SELECT WHEN W-IS-B.
           05 W-B-KEY PIC X.
              88 W-IS-B VALUE "B".
           05 W-B-TXT PIC X(4).
       WORKING-STORAGE SECTION.
       01 CS PIC XX VALUE "??".
       01 WS PIC XX VALUE "??".
       01 SRC PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       C-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FC.
       C-ERR-P.
           DISPLAY "USE FC " CS
           RESUME AT NEXT STATEMENT.
       W-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FW.
       W-ERR-P.
           DISPLAY "USE FW " WS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT FP
           MOVE "Aaaa" TO PR
           WRITE PR
           MOVE "Zzzz" TO PR
           WRITE PR
           CLOSE FP
           OPEN INPUT FC
           READ FC
           DISPLAY "READ A " CS
           READ FC
           DISPLAY "READ Z " CS
           CLOSE FC
           OPEN OUTPUT FW
           MOVE "Aaaa" TO SRC
           WRITE FILE FW FROM SRC
           DISPLAY "WRITE A " WS
           MOVE "Zzzz" TO SRC
           WRITE FILE FW FROM SRC
           DISPLAY "WRITE Z " WS
           CLOSE FW
           STOP RUN.
