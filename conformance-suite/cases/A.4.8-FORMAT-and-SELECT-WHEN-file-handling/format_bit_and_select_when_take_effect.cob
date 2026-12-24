      *>--- conformance-case
      *> id: format_bit_and_select_when_take_effect
      *> rules: [DOC-A.4.8-1, DOC-A.4.8-2, 2014-DOC-A.4.7-1,
      *>    2014-DOC-A.4.7-2]
      *> accept: {from: 2014}
      *> requires: [A.4.8, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:A.4.8 (§2014:A.4.7): the FORMAT clause and the SELECT
      *> WHEN clause. The record descriptions A-R and B-R are selected
      *> by the first character. A READ of a file with a FORMAT clause
      *> evaluates the conditions (§2023:13.18.51.4 GR1), and when none
      *> is true it is unsuccessful with I-O status 45 (GR4). A WRITE
      *> with a record-name selects nothing, so the record Z can be
      *> written. FORMAT BIT selects the bit item of A-R, which comes
      *> back as it was (§2023:13.18.24.4 GR5, GR11).
      *> The status 45 is critical: the USE procedure ends with RESUME,
      *> so what follows is not left to the implementor.
      *> Fails if either clause is read and not used: the third READ is
      *> then successful, 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTSW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "FMTSW1.DAT" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
           FORMAT BIT DATA.
       01  A-R SELECT WHEN IS-A.
           05  A-KEY  PIC X.
               88  IS-A VALUE "A".
           05  A-BITS PIC 1(8) USAGE BIT.
       01  B-R SELECT WHEN IS-B.
           05  B-KEY  PIC X.
               88  IS-B VALUE "B".
           05  B-TXT  PIC X.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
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
           MOVE "A" TO A-KEY
           MOVE B"10110010" TO A-BITS
           WRITE A-R
           MOVE "BT" TO B-R
           WRITE B-R
           MOVE "ZT" TO B-R
           WRITE B-R
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "NO RECORD" END-READ
           IF A-KEY = "A" AND A-BITS = B"10110010"
               DISPLAY "READ A " FS
           ELSE DISPLAY "A CHANGED " FS END-IF
           READ F AT END DISPLAY "NO RECORD" END-READ
           IF B-KEY = "B" AND B-TXT = "T" DISPLAY "READ B " FS
           ELSE DISPLAY "B CHANGED " FS END-IF
           DISPLAY "READ Z"
           READ F AT END DISPLAY "NO RECORD" END-READ
           DISPLAY "THEN " FS
           CLOSE F
           STOP RUN.
