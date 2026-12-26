      *>--- conformance-case
      *> id: debug-contents-of-a-file-record-alone-85
      *> rules: [1985-GR-XV.3.2.4-15]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.4 GR15: "DEBUG-CONTENTS is a data item that is
      *> large enough to contain the data required by the following
      *> general rules." After a READ statement that data is the record
      *> read. The file is the only item that is monitored, and its
      *> record of 150 characters ends in RRW. A compiler that sizes
      *> DEBUG-CONTENTS by the identifiers and the fixed texts alone,
      *> and forgets the records of the files, cuts the record off and
      *> does not show RRW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGFREC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WIDE-FILE ASSIGN TO "DBGFREC".
       DATA DIVISION.
       FILE SECTION.
       FD  WIDE-FILE.
       01  WIDE-REC.
           02  WIDE-REST PIC X(149).
           02  WIDE-LAST PIC X.
       WORKING-STORAGE SECTION.
       01  READING-IT PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON WIDE-FILE.
       D1-A.
           IF READING-IT = "Y"
               DISPLAY "RECORD [" DEBUG-CONTENTS (148:3) "]".
       END DECLARATIVES.
       M SECTION.
       M1.
           OPEN OUTPUT WIDE-FILE.
           MOVE ALL "R" TO WIDE-REST.
           MOVE "W" TO WIDE-LAST.
           WRITE WIDE-REC.
           CLOSE WIDE-FILE.
           OPEN INPUT WIDE-FILE.
           MOVE "Y" TO READING-IT.
           READ WIDE-FILE AT END DISPLAY "AT END".
           MOVE "N" TO READING-IT.
           CLOSE WIDE-FILE.
           STOP RUN.
