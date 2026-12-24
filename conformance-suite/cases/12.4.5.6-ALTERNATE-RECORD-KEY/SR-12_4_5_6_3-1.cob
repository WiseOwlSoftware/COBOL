      *>--- conformance-case
      *> id: SR-12_4_5_6_3-1
      *> rules: [SR-12.4.5.6.3-1, 2014-SR-12.4.4.5.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The rule is §2014:12.4.4.5.2 SR1 at 2014.
      *> §2023:12.4.5.6.3 SR1 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the WEAK drafts (checked against the 2023 text,
      *> §2023:12.4.5.6.3 SR1) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "ALTKEY.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK
               ALTERNATE RECORD KEY IS AK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05  PK  PIC X(4).
           05  AK.
               10  AK-CH PIC X OCCURS 4 TIMES.
           05  TXT PIC X(8).
           05  TAGS PIC X OCCURS 2 TIMES.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "0001" TO PK
           MOVE "ZZZZ" TO AK
           MOVE "FIRST" TO TXT
           MOVE "AB" TO TAGS(1) TAGS(2)
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE FAILED" END-WRITE
           MOVE "0002" TO PK
           MOVE "AAAA" TO AK
           MOVE "SECOND" TO TXT
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE FAILED" END-WRITE
           MOVE "0003" TO PK
           MOVE "MMMM" TO AK
           MOVE "THIRD" TO TXT
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE FAILED" END-WRITE
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "AAAA" TO AK
           READ IDX-FILE KEY IS AK
               INVALID KEY DISPLAY "INVALID"
           END-READ
           DISPLAY PK " " AK " " AK-CH(1)
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY PK " " AK " " AK-CH(1)
           CLOSE IDX-FILE
           STOP RUN.
