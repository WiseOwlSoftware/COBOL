      *>--- conformance-case
      *> id: pb8242_format_written_and_read_by_other_entries
      *> rules: [GR-13.18.51.4-2, GR-13.18.51.4-3, DOC-A.1-85,
      *>    2014-GR-13.18.51.3-2, 2014-GR-13.18.51.3-3,
      *>    2014-DOC-A.1-78]
      *> accept: {from: 2014}
      *> constructs: [format-clause-2002]
      *> requires: [A.3-23, A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8242. A SELECT WHEN clause has no effect for a
      *> WRITE that names a record (§2023:13.18.51.4 GR2,
      *> §2014:13.18.51.3 GR2), so WRITE R-NUM is converted by
      *> R-NUM: -12 is the text -012. The READ selects the first
      *> description whose condition is true (GR3), R-TEXT when the
      *> key is T, and R-TEXT restores the four characters of the
      *> text as they are. A record whose key selects R-NUM is
      *> restored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8242D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p8242d.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 200 CHARACTERS
           FORMAT CHARACTER DATA.
       01 R-TEXT SELECT WHEN IS-TEXT.
          05 K-TEXT PIC X.
             88 IS-TEXT VALUE "T".
          05 T-TEXT PIC X(4).
       01 R-NUM SELECT WHEN OTHER.
          05 K-NUM PIC X.
          05 N-NUM PIC S9(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "T" TO K-NUM.
           MOVE -12 TO N-NUM.
           WRITE R-NUM.
           DISPLAY "WRITE " FS.
           MOVE "N" TO K-NUM.
           MOVE -12 TO N-NUM.
           WRITE R-NUM.
           DISPLAY "WRITE " FS.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "END" END-READ.
           DISPLAY "READ " FS " " K-TEXT " [" T-TEXT "]".
           READ F AT END DISPLAY "END" END-READ.
           DISPLAY "READ " FS " " K-NUM.
           IF N-NUM = -12 DISPLAY "MINUS TWELVE" END-IF.
           CLOSE F.
           STOP RUN.
