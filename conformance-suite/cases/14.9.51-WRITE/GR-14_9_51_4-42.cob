      *>--- conformance-case
      *> id: GR-14_9_51_4-42
      *> rules: [GR-14.9.51.4-42, 2014-GR-14.9.47.3-38,
      *>    2014-GR-9.1.7.3-p3, GR-9.1.7.4-p3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.4 GR42 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTINV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "WRTSEQ"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS S-KEY
               FILE STATUS IS WS-SST.
           SELECT RFILE ASSIGN TO "WRTRND"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-ALT
               FILE STATUS IS WS-RST.
       DATA DIVISION.
       FILE SECTION.
       FD SFILE.
       01 S-REC.
          05 S-KEY  PIC X(4).
          05 S-DATA PIC X(6).
       FD RFILE.
       01 R-REC.
          05 R-KEY  PIC X(4).
          05 R-ALT  PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-SST PIC XX.
       01 WS-RST PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT SFILE
           MOVE "BBBB" TO S-KEY
           MOVE "DATA1" TO S-DATA
           WRITE S-REC
               INVALID KEY DISPLAY "S1 INVALID " WS-SST
               NOT INVALID KEY DISPLAY "S1 VALID " WS-SST
           END-WRITE
           MOVE "AAAA" TO S-KEY
           WRITE S-REC
               INVALID KEY DISPLAY "S2 INVALID " WS-SST
               NOT INVALID KEY DISPLAY "S2 VALID " WS-SST
           END-WRITE
           CLOSE SFILE
           OPEN OUTPUT RFILE
           MOVE "AAAA" TO R-KEY
           MOVE "XXXX" TO R-ALT
           WRITE R-REC
               INVALID KEY DISPLAY "R1 INVALID " WS-RST
               NOT INVALID KEY DISPLAY "R1 VALID " WS-RST
           END-WRITE
           MOVE "AAAA" TO R-KEY
           MOVE "YYYY" TO R-ALT
           WRITE R-REC
               INVALID KEY DISPLAY "R2 INVALID " WS-RST
               NOT INVALID KEY DISPLAY "R2 VALID " WS-RST
           END-WRITE
           MOVE "CCCC" TO R-KEY
           MOVE "XXXX" TO R-ALT
           WRITE R-REC
               INVALID KEY DISPLAY "R3 INVALID " WS-RST
               NOT INVALID KEY DISPLAY "R3 VALID " WS-RST
           END-WRITE
           CLOSE RFILE
           STOP RUN.
