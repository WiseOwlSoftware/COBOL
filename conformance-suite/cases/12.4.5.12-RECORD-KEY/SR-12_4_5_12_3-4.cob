      *>--- conformance-case
      *> id: SR-12_4_5_12_3-4
      *> rules: [SR-12.4.5.12.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.12.3 SR4 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "VKEYIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           RECORD IS VARYING IN SIZE FROM 8 TO 20 CHARACTERS
               DEPENDING ON WLEN.
       01  IREC.
           05 IKEY  PIC X(5).
           05 IDATA PIC X(15).
       WORKING-STORAGE SECTION.
       01  WLEN PIC 99.
       01  WLEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "AAAAA" TO IKEY
           MOVE "XYZ" TO IDATA
           MOVE 8 TO WLEN
           WRITE IREC INVALID KEY DISPLAY "WRITE1 FAIL" END-WRITE
           MOVE "BBBBB" TO IKEY
           MOVE "LONGRECORD12345" TO IDATA
           MOVE 20 TO WLEN
           WRITE IREC INVALID KEY DISPLAY "WRITE2 FAIL" END-WRITE
           CLOSE IFILE
           OPEN INPUT IFILE
           MOVE "BBBBB" TO IKEY
           READ IFILE INVALID KEY DISPLAY "NOTFOUND B" END-READ
           MOVE WLEN TO WLEN-E
           DISPLAY "LEN=" WLEN-E
           DISPLAY IREC(1:WLEN)
           MOVE "AAAAA" TO IKEY
           READ IFILE INVALID KEY DISPLAY "NOTFOUND A" END-READ
           MOVE WLEN TO WLEN-E
           DISPLAY "LEN=" WLEN-E
           DISPLAY IREC(1:WLEN)
           CLOSE IFILE
           STOP RUN.
