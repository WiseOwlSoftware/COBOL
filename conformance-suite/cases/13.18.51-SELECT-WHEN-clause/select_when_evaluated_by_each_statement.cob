      *>--- conformance-case
      *> id: select_when_evaluated_by_each_statement
      *> rules: [SR-13.18.51.3-6, GR-13.18.51.4-1, GR-13.18.51.4-3,
      *>    GR-13.18.51.4-4, 2014-SR-13.18.51.2-6,
      *>    2014-GR-13.18.51.3-1, 2014-GR-13.18.51.3-3,
      *>    2014-GR-13.18.51.3-4, GR-9.1.13.7-5, 2014-GR-9.1.12.6-5,
      *>    2002-GR-9.1.12.6-5]
      *> accept: {from: 2002}
      *> requires: [A.3-27, A.3-32, A.3-35, A.4.8, A.4.12, A.4.13]
      *> source-format: fixed
      *>---
      *> §2014:13.18.51.3 GR1: for a file with a CODE-SET or FORMAT
      *> clause the SELECT WHEN clauses "are evaluated for READ
      *> statements, for REWRITE statements with the FILE phrase, and
      *> for WRITE statements with the FILE phrase". GR4: when no entry
      *> is selected the statement is unsuccessful, and the I-O status
      *> is 45, record identification failure (§2014:9.1.12).
      *> GR3: the conditions are evaluated in the order written "until
      *> the evaluation is true", and OTHER is always true. F has the
      *> entries A and B alone, so A is selected by the first, B only
      *> by the second, and Z by none. G has a last entry with OTHER,
      *> the place §2014:13.18.51.2 SR6 gives it, so it takes Z, which
      *> F then cannot read.
      *> The status 45 is critical: the USE procedure ends with RESUME,
      *> so what follows is not left to the implementor.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWEACH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "sweach.dat" FILE STATUS IS FS.
           SELECT G ASSIGN TO "sweach.dat" FILE STATUS IS GS.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS STD.
       01  F-A SELECT WHEN F-IS-A.
           05  F-A-KEY PIC X.
               88  F-IS-A VALUE "A".
           05  F-A-TXT PIC X(3).
       01  F-B SELECT WHEN F-IS-B.
           05  F-B-KEY PIC X.
               88  F-IS-B VALUE "B".
           05  F-B-TXT PIC X(3).
       FD  G CODE-SET IS STD.
       01  G-A SELECT WHEN G-IS-A.
           05  G-A-KEY PIC X.
               88  G-IS-A VALUE "A".
           05  G-A-TXT PIC X(3).
       01  G-O SELECT WHEN OTHER.
           05  G-O-KEY PIC X.
           05  G-O-TXT PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  GS PIC XX.
       01  W-A PIC X(4) VALUE "Aone".
       01  W-B PIC X(4) VALUE "Btwo".
       01  W-Z PIC X(4) VALUE "Zzzz".
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-USE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       F-USE-P.
           DISPLAY "FAILURE " FS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           DISPLAY "WRITE Z"
           WRITE FILE F FROM W-Z
           WRITE FILE F FROM W-A
           DISPLAY "WRITE A " FS
           WRITE FILE F FROM W-B
           DISPLAY "WRITE B " FS
           CLOSE F
           OPEN I-O F
           READ F AT END DISPLAY "NO RECORD" END-READ
           DISPLAY "READ A " FS " " F-A
           DISPLAY "REWRITE Z"
           REWRITE FILE F FROM W-Z
           READ F AT END DISPLAY "NO RECORD" END-READ
           DISPLAY "READ B " FS " " F-B
           REWRITE FILE F FROM W-A
           DISPLAY "REWRITE A " FS
           CLOSE F
           OPEN OUTPUT G
           WRITE FILE G FROM W-Z
           DISPLAY "OTHER WRITE " GS
           CLOSE G
           OPEN INPUT G
           READ G AT END DISPLAY "NO RECORD" END-READ
           DISPLAY "OTHER READ " GS " " G-O
           CLOSE G
           OPEN INPUT F
           DISPLAY "READ Z"
           READ F AT END DISPLAY "NO RECORD" END-READ
           CLOSE F
           DISPLAY "END"
           STOP RUN.
