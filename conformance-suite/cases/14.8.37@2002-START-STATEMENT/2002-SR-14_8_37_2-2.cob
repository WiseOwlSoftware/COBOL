      *>--- conformance-case
      *> id: 2002-SR-14_8_37_2-2
      *> rules: [2002-SR-14.8.37.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.37.2 SR2 (START statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR2: for a sequential file FIRST or LAST shall be
      *> specified. GR20: if FIRST is specified the file position
      *> indicator is set to 1 if records exist; what the text leaves to
      *> the implementor, which this test does not show: GR20: '...or
      *> the physical file does not support the ability to position at
      *> the first record, the I-O status ... is set to 23'. Whether the
      *> file can be positioned is left to the processor, so 00 vs 23 is
      *> open; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STSEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "STSEQ.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE.
       01  SREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE SPACES.
       01  WS-FLAG PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SFILE
           MOVE "AAAA" TO SREC
           WRITE SREC
           MOVE "BBBB" TO SREC
           WRITE SREC
           CLOSE SFILE
           OPEN INPUT SFILE
           READ SFILE
           READ SFILE
           START SFILE FIRST
               INVALID KEY MOVE "I" TO WS-FLAG
               NOT INVALID KEY MOVE "N" TO WS-FLAG
           END-START
           IF WS-STAT = "23" AND WS-FLAG = "I"
               DISPLAY "START OK"
           ELSE
               IF WS-STAT = "00" AND WS-FLAG = "N"
                   READ SFILE
                   IF WS-STAT = "00" AND SREC = "AAAA"
                       DISPLAY "START OK"
                   ELSE
                       DISPLAY "READ BAD"
                   END-IF
               ELSE
                   DISPLAY "START BAD"
               END-IF
           END-IF
           CLOSE SFILE
           STOP RUN.
