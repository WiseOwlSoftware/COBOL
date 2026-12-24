      *>--- conformance-case
      *> id: 2014-GR-13_18_13_3-5
      *> rules: [2014-GR-13.18.13.3-5]
      *> accept: [2014]
      *> requires: [2014-A.3-9, 2014-A.3-17, 2014-A.3-21, 2014-A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.13.3 GR5 (CODE-SET clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "o.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           FORMAT CHARACTER NUMERIC DATA CODE-SET IS A-EBC.
       01  F-REC SELECT WHEN IS-A.
           05  F-KEY  PIC X.
               88  IS-A VALUE "A".
           05  F-NUM  PIC 9(4) PACKED-DECIMAL.
           05  F-BIN  PIC 9(4) BINARY.
       01  G-REC SELECT WHEN OTHER.
           05  G-TEXT PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "A" TO F-KEY.
           MOVE 1234 TO F-NUM.
           MOVE 77 TO F-BIN.
           WRITE F-REC.
           CLOSE F.
           MOVE SPACES TO F-REC.
           OPEN INPUT F.
           READ F AT END DISPLAY "END".
           IF F-KEY = "A" AND F-NUM = 1234 AND F-BIN = 77
               DISPLAY "RESTORED"
           ELSE
               DISPLAY "WRONG"
           END-IF.
           CLOSE F.
           STOP RUN.
