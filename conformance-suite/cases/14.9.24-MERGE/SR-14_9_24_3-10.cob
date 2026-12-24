      *>--- conformance-case
      *> id: SR-14_9_24_3-10
      *> rules: [SR-14.9.24.3-10, 2014-SR-14.9.23.2-10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.3 SR10: for an indexed file-name-4 "the first
      *> specification of data-name-1 shall be associated with an ASCENDING
      *> phrase and the data item referenced by that data-name-1 shall occupy
      *> the same byte positions in its record as the data item associated
      *> with the prime record key for that file." S-KEY and O-KEY are both
      *> the first two bytes of their records.
      *> Fails if the compiler refuses the indexed file, or does not write
      *> the four records to it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGIDX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SRT ASSIGN TO "MRGWRK.TMP".
           SELECT OUTF ASSIGN TO "MRGOUT.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS O-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IN1.
       01 IN1-REC PIC X(6).
       FD IN2.
       01 IN2-REC PIC X(6).
       SD SRT.
       01 S-REC.
          05 S-KEY  PIC X(2).
          05 S-DATA PIC X(4).
       FD OUTF.
       01 O-REC.
          05 O-KEY  PIC X(2).
          05 O-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "01AAAA" TO IN1-REC
           WRITE IN1-REC
           MOVE "03CCCC" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "02BBBB" TO IN2-REC
           WRITE IN2-REC
           MOVE "04DDDD" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           MERGE SRT ON ASCENDING KEY S-KEY
               USING IN1 IN2
               GIVING OUTF
           OPEN INPUT OUTF
           PERFORM UNTIL WS-EOF = "Y"
               READ OUTF NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY O-REC
               END-READ
           END-PERFORM
           CLOSE OUTF
           STOP RUN.
