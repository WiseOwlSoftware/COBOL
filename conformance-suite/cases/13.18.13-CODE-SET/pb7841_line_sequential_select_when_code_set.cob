      *>--- conformance-case
      *> id: pb7841_line_sequential_select_when_code_set
      *> rules: [GR-13.18.13.4-4, GR-13.18.13.4-6]
      *> accept: {from: 2023}
      *> constructs: [select-when-clause-2002]
      *> requires: [A.1-184-ebcdic, A.3-27, A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 13.18.13.4 GR6 b): "On output, each native coded character in the record is replaced for the
      *> storage medium with its associated coded character as defined in the alphabet being used", for the items of the
      *> entry its SELECT WHEN clause selects (GR4).
      *> A B C are the single bytes X'C1' X'C2' X'C3' in EBCDIC, displayed as their ordinal positions, and the READ
      *> converts them back and fills the record with spaces.
      *> Why it can fail: the converted bytes encoded once more by the line sequential file's own character set, which
      *> makes two bytes of each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7841A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7841A.dat"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS FS.
           SELECT R ASSIGN TO "PB7841A.dat" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS A-EBC.
       01  F1 SELECT WHEN K1.
           05  F1-K PIC X.
               88  K1 VALUE "A".
           05  F1-T PIC X(5).
       01  F2 SELECT WHEN OTHER.
           05  F2-K PIC X.
           05  F2-T PIC X(3).
       FD  R.
       01  R-REC PIC X.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  I PIC 9.
       01  O PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "ABC" TO F1.
           WRITE F1.
           DISPLAY "WRITE " FS.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "NO RECORD" END-READ.
           DISPLAY "READ " FS " [" F1 "]".
           CLOSE F.
           OPEN INPUT R.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               READ R AT END DISPLAY "NO BYTE" END-READ
               MOVE FUNCTION ORD(R-REC) TO O
               DISPLAY "M " O
           END-PERFORM.
           CLOSE R.
           STOP RUN.
