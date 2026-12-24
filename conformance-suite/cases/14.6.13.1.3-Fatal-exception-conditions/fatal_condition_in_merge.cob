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
      *> The implicit OPEN of the GIVING file PAGED raises the fatal
      *> EC-I-O-LINAGE, because its page size is zero (13.18.34.4 6)).
      *> The rule of MERGE for it is 14.9.24.4 12) a): "If a fatal
      *> exception condition exists as a result of this implicit OPEN
      *> statement and there is an applicable USE procedure that
      *> completes normally, processing for the file connector that
      *> caused the exception condition is bypassed." So the statement
      *> goes on with PLAIN, which receives the merged records, and the
      *> statement after MERGE runs.
      *> Fails if 14.6.13.1.3 5) is applied to the MERGE statement: the
      *> run unit then ends after the declarative.
       >>TURN EC-I-O-LINAGE CHECKING ON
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
           SELECT PAGED ASSIGN TO "MRGF3.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT PLAIN ASSIGN TO "MRGF4.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT M-FILE ASSIGN TO "MRGF5.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  IN-1.
       01  IN-1-REC  PIC X(3).
       FD  IN-2.
       01  IN-2-REC  PIC X(3).
       FD  PAGED LINAGE IS P-SIZE LINES.
       01  PAGED-REC PIC X(3).
       FD  PLAIN.
       01  PLAIN-REC PIC X(3).
       SD  M-FILE.
       01  M-REC     PIC X(3).
       WORKING-STORAGE SECTION.
       01  P-SIZE    PIC 99 VALUE 0.
       01  AT-END-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-LINAGE.
       D1-P.
           DISPLAY "USE " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT IN-1 IN-2
           MOVE "AAA" TO IN-1-REC
           WRITE IN-1-REC
           MOVE "BBB" TO IN-2-REC
           WRITE IN-2-REC
           CLOSE IN-1 IN-2
           MERGE M-FILE ON ASCENDING KEY M-REC
               COLLATING SEQUENCE IS ISO-SEQ
               USING IN-1 IN-2
               GIVING PAGED PLAIN
           DISPLAY "AFTER MERGE"
           OPEN INPUT PLAIN
           PERFORM UNTIL AT-END-SW = "Y"
               READ PLAIN
                   AT END MOVE "Y" TO AT-END-SW
                   NOT AT END DISPLAY "PLAIN " PLAIN-REC
               END-READ
           END-PERFORM
           CLOSE PLAIN
           STOP RUN.
