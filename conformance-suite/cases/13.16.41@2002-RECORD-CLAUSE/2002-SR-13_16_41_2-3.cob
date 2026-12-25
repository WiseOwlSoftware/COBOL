      *>--- conformance-case
      *> id: 2002-SR-13_16_41_2-3
      *> rules: [SR-13.18.43.3-4, 2002-SR-13.16.41.2-3, 2002-SR-13.16.22.2-1, 2014-SR-13.18.24.2-1, SR-13.18.24.3-1, GR-13.18.43.4-7, 2002-GR-13.16.41.3-14, 2014-GR-13.18.43.3-14, GR-13.18.43.4-14,
      *>    2002-GR-13.16.41.3-7, 2014-GR-13.18.43.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.41.2 SR3 (RECORD clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Records of 5 and 10 bytes lie within FROM 5 TO 10, as SR3
      *> permits; GR15 sets WS-LEN to each record's size. But DISPLAY of
      *> unedited numeric WS-LEN breaks portability; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.43.3 SR4: the two records have just the least and
      *> the greatest number of bytes. Fails if either is refused or
      *> read back with another size.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECVAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RECVAR.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F
           RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS
               DEPENDING ON WS-LEN.
       01 SHORT-REC PIC X(5).
       01 LONG-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 99.
       01 ED-LEN PIC Z9.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "ABCDE" TO SHORT-REC
           MOVE 5 TO WS-LEN
           WRITE SHORT-REC
           MOVE "0123456789" TO LONG-REC
           MOVE 10 TO WS-LEN
           WRITE LONG-REC
           CLOSE F
           OPEN INPUT F
           READ F
           MOVE WS-LEN TO ED-LEN
           DISPLAY ED-LEN " " SHORT-REC
           READ F
           MOVE WS-LEN TO ED-LEN
           DISPLAY ED-LEN " " LONG-REC
           CLOSE F
           STOP RUN.
