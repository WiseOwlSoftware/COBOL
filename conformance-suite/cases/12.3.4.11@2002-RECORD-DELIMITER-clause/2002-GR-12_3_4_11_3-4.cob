      *>--- conformance-case
      *> id: 2002-GR-12_3_4_11_3-4
      *> rules: [2002-GR-12.3.4.11.3-4, 2014-FMT-12.4.4.10.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.11.3 GR4 (RECORD DELIMITER clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR4: if feature-name-1 is specified, the
      *> length method is that associated with feature-name-1 by the
      *> implementor. The test uses STANDARD-1 (GR2: magnetic tape), not
      *> feature-name-1; what the text leaves to the implementor, which
      *> this test does not show: SR2: 'The implementor shall specify
      *> the names available for use as feature-name-1'; GR4: method
      *> 'associated with feature-name-1 by the implementor'. No
      *> feature-name is portable; STANDARD-1 needs a reel device (B.3
      *> item 10) (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.3-10); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> BYTE-LENGTH: a RECORD clause and its DEPENDING ON item count
      *> bytes (§2002:13.16.41.3 GR3), and the bytes per character are
      *> the implementor's (§2002:B.1 item 173), so the lengths are
      *> taken in bytes and turned into characters for the DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECDELIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "DELIMF"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE FROM 1 CHARACTERS
               DEPENDING ON WS-LEN.
       01  F-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99.
       01  WS-CH  PIC 99.
       01  WS-LEN-E PIC Z9.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "ABC" TO F-REC
           MOVE FUNCTION BYTE-LENGTH (F-REC (1:3)) TO WS-LEN
           WRITE F-REC
           MOVE "HELLOWORLD" TO F-REC
           MOVE FUNCTION BYTE-LENGTH (F-REC (1:10)) TO WS-LEN
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           PERFORM UNTIL WS-EOF = "Y"
               READ F
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       COMPUTE WS-CH =
                           WS-LEN / FUNCTION BYTE-LENGTH (F-REC (1:1))
                       MOVE WS-CH TO WS-LEN-E
                       DISPLAY WS-LEN-E " " F-REC(1:WS-CH)
               END-READ
           END-PERFORM
           CLOSE F
           STOP RUN.
