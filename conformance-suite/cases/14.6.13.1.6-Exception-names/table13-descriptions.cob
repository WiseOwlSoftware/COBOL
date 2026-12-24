      *>--- conformance-case
      *> id: table13-descriptions
      *> rules: [GR-14.6.13.1.6-p4, GR-14.6.13.1.6-p2,
      *>     GR-14.6.13.1.6-T13.13, GR-14.6.13.1.6-T13.93,
      *>     GR-14.6.13.1.6-T13.94]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.6: "Description - A brief description of what
      *> the exception condition means." Each statement of the main
      *> section meets one description of Table 13, and the
      *> declarative shows the exception-name that the table gives for
      *> it: a subscript out of bounds, a reference modifier out of
      *> bounds, a division by zero, a STRING and an UNSTRING overflow
      *> condition, a SEARCH that no element matches, a SEARCH whose
      *> initial index is out of range, a function argument error, a
      *> called program not found, I-O status "1x" and a based item
      *> whose data-pointer is NULL.
      *> Fails if a condition is raised under another name of the
      *> table, or is not raised: its line then differs or is missing.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T13DESC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "T13DESC.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  T.
           05  T-E PIC X OCCURS 3 TIMES INDEXED BY IX VALUE "A".
       01  S       PIC X(5) VALUE "ABCDE".
       01  I       PIC 99 VALUE 7.
       01  Z       PIC 9 VALUE 0.
       01  R       PIC 9(3) VALUE 0.
       01  X1      PIC X VALUE SPACE.
       01  X2      PIC X(2) VALUE SPACES.
       01  NEG     PIC S9 VALUE -4.
       01  B       PIC X BASED.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       D1-P.
           DISPLAY "  " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "SUBSCRIPT"
           MOVE T-E (I) TO X1
           DISPLAY "REFERENCE MODIFIER"
           MOVE S (I:1) TO X1
           DISPLAY "DIVISION BY ZERO"
           DIVIDE 5 BY Z GIVING R
           DISPLAY "STRING"
           STRING S DELIMITED BY SIZE INTO X2
           DISPLAY "UNSTRING"
           UNSTRING S INTO X1
           DISPLAY "NO MATCH"
           SET IX TO 1
           SEARCH T-E WHEN T-E (IX) = "Z" DISPLAY "FOUND" END-SEARCH
           DISPLAY "INITIAL INDEX"
           SET IX TO 3
           SET IX UP BY 1
           SEARCH T-E WHEN T-E (IX) = "A" DISPLAY "FOUND" END-SEARCH
           DISPLAY "FUNCTION ARGUMENT"
           COMPUTE R = FUNCTION SQRT (NEG)
           DISPLAY "PROGRAM NOT FOUND"
           CALL "T13NOSUCHPROGRAM"
           DISPLAY "AT END"
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
           READ F1
           CLOSE F1
           DISPLAY "NULL POINTER"
           MOVE "X" TO B
           DISPLAY "DONE"
           STOP RUN.
