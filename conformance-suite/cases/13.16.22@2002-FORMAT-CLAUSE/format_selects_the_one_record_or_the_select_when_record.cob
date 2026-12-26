      *>--- conformance-case
      *> id: format_selects_the_one_record_or_the_select_when_record
      *> rules: [2002-GR-13.16.22.3-2, 2014-GR-13.18.24.3-2,
      *>    GR-13.18.24.4-2]
      *> accept: {from: 2002}
      *> requires: [A.3-15, A.3-23, A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:13.16.22.3 GR2, §2014:13.18.24.3 GR2: which description formats a record.
      *> a) F1 has one record description entry, and that one is
      *> selected. b) F2 has two, and the one its SELECT WHEN
      *> clause identifies is selected. Under FORMAT NUMERIC DATA
      *> the binary and the packed items are formatted (GR6), and
      *> GR11 gives them back when read with the same clause.
      *> No REWRITE can be shown: a file with a FORMAT clause is
      *> not opened I-O (§2002:14.8.26.2 SR7). F1: a record is
      *> written and read. F2: a record of each description; H2 of
      *> the first is binary and lies where the second has letters,
      *> so a record written by one description and read by the
      *> other is not given back where the representation differs
      *> from the internal one.
      *> The representation may be the internal one (GR10), so
      *> which description was selected shows only so far. Fails if
      *> a value is not given back, as when a WRITE and a READ
      *> select different descriptions and the representations
      *> differ. A record that no clause selects gets status 45:
      *> 2002-GR-13_16_49_3-4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTSEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FMTSEL1.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT F2 ASSIGN TO "FMTSEL2.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           FORMAT NUMERIC DATA.
       01  R1.
           05  G1 PIC X(3).
           05  G2 PIC S9(4) USAGE BINARY.
           05  G3 PIC S9(3)V99 USAGE PACKED-DECIMAL.
       FD  F2 RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           FORMAT NUMERIC DATA.
       01  R2 SELECT WHEN IS-NUM.
           05  H1 PIC X.
               88  IS-NUM VALUE "N".
           05  H2 PIC S9(9) USAGE BINARY.
       01  R3 SELECT WHEN IS-TEXT.
           05  J1 PIC X.
               88  IS-TEXT VALUE "T".
           05  J2 PIC X(9).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "ABC" TO G1
           MOVE -1234 TO G2
           MOVE 12.34 TO G3
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           MOVE SPACES TO G1
           MOVE 0 TO G2 G3
           READ F1
           IF G1 = "ABC" AND G2 = -1234 AND G3 = 12.34
               DISPLAY "ONE RECORD"
           ELSE
               DISPLAY "WRONG: ONE RECORD"
           END-IF
           CLOSE F1
           OPEN OUTPUT F2
           MOVE "N" TO H1
           MOVE -123456789 TO H2
           WRITE R2
           MOVE "T" TO J1
           MOVE "ABCDEFGHI" TO J2
           WRITE R3
           CLOSE F2
           OPEN INPUT F2
           READ F2
           IF IS-NUM AND H2 = -123456789
               DISPLAY "NUMERIC RECORD"
           ELSE
               DISPLAY "WRONG: NUMERIC RECORD"
           END-IF
           READ F2
           IF IS-TEXT AND J2 = "ABCDEFGHI"
               DISPLAY "TEXT RECORD"
           ELSE
               DISPLAY "WRONG: TEXT RECORD"
           END-IF
           CLOSE F2
           STOP RUN.
