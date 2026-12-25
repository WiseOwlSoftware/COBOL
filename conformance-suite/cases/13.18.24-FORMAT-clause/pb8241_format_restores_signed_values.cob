      *>--- conformance-case
      *> id: pb8241_format_restores_signed_values
      *> rules: [GR-13.18.24.4-11, GR-13.18.24.4-9,
      *>    2014-GR-13.18.24.3-11, 2002-GR-13.16.22.3-11, DOC-A.1-85,
      *>    2014-DOC-A.1-78, 2002-DOC-B.1-65, FMT-13.18.24.2,
      *>    2014-GR-9.1.1-p6, 2002-GR-9.1.1-p6, 2002-GR-13.16.22.3-9,
      *>    2014-GR-13.18.24.3-9]
      *> accept: {from: 2002}
      *> constructs: [format-clause-2002]
      *> requires: [A.3-15, A.3-23, A.4.8]
      *> source-format: fixed
      *>---
      *> kb/Work PB8241, the control of
      *> pb8241_format_restores_every_content: the values a MOVE
      *> stores in items of every kind of sign are read back,
      *> negative, positive and zero (§2023:13.18.24.4 GR9, GR11).
      *> An unsigned item receives the absolute value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8241B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p8241b.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 200 CHARACTERS
           FORMAT NUMERIC CHARACTER DATA.
       01 F-REC.
          05 C-ZONED PIC S99.
          05 C-LEAD PIC S99 SIGN IS LEADING.
          05 C-SEP PIC S9(3) SIGN TRAILING SEPARATE.
          05 C-PACK PIC S9(3) PACKED-DECIMAL.
          05 C-UPACK PIC 9(3) PACKED-DECIMAL.
          05 C-BIN PIC S9(4) BINARY.
          05 C-NAT PIC S9(3) USAGE NATIONAL
               SIGN IS TRAILING SEPARATE.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE -12 TO C-ZONED C-LEAD.
           MOVE -345 TO C-SEP C-PACK C-UPACK C-NAT.
           MOVE -9999 TO C-BIN.
           WRITE F-REC.
           MOVE 98 TO C-ZONED C-LEAD.
           MOVE 987 TO C-SEP C-PACK C-UPACK C-NAT.
           MOVE 9999 TO C-BIN.
           WRITE F-REC.
           MOVE 0 TO C-ZONED C-LEAD.
           MOVE 0 TO C-SEP C-PACK C-UPACK C-NAT.
           MOVE 0 TO C-BIN.
           WRITE F-REC.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "END" END-READ.
           IF C-ZONED = -12 AND C-LEAD = -12 AND C-SEP = -345
               AND C-PACK = -345 AND C-UPACK = 345
               AND C-NAT = -345 AND C-BIN = -9999
               DISPLAY "RECORD 1 RESTORED"
           ELSE DISPLAY "RECORD 1 CHANGED" END-IF.
           READ F AT END DISPLAY "END" END-READ.
           IF C-ZONED = 98 AND C-LEAD = 98 AND C-SEP = 987
               AND C-PACK = 987 AND C-UPACK = 987
               AND C-NAT = 987 AND C-BIN = 9999
               DISPLAY "RECORD 2 RESTORED"
           ELSE DISPLAY "RECORD 2 CHANGED" END-IF.
           READ F AT END DISPLAY "END" END-READ.
           IF C-ZONED = 0 AND C-LEAD = 0 AND C-SEP = 0
               AND C-PACK = 0 AND C-UPACK = 0
               AND C-NAT = 0 AND C-BIN = 0
               DISPLAY "RECORD 3 RESTORED"
           ELSE DISPLAY "RECORD 3 CHANGED" END-IF.
           CLOSE F.
           STOP RUN.
