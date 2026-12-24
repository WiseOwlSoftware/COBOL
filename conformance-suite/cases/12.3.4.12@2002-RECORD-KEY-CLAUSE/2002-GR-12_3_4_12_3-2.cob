      *>--- conformance-case
      *> id: 2002-GR-12_3_4_12_3-2
      *> rules: [2002-GR-12.3.4.12.3-2, 2014-GR-12.4.4.11.3-2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-26, 2014-A.3-34]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.12.3 GR2 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR2: Record-key-name-1 defines a record key
      *> consisting of the concatenation of all occurrences of
      *> data-name-2 in the order specified. Keys are KB||KA: B1, A2,
      *> C3; what the text leaves to the implementor, which this test
      *> does not show: B.3 item 26: 'The capability of specifying the
      *> SOURCE phrase of the RECORD KEY clause is dependent on an
      *> operating environment that supports this capability.' Support
      *> for the whole form is left open. Key order also reads the
      *> native sequence (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-26); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> COLLATING SEQUENCE IS STD1 in the file control entry: with
      *> none the native alphanumeric collating sequence, which is the
      *> implementor's, orders the key (§2002:12.3.4.6.3 GR4);
      *> STANDARD-1 orders it A < B < C (GR2). The PROGRAM COLLATING SEQUENCE does
      *> not govern record keys. SOURCE is a processor-dependent claim
      *> (§2002:B.3 item 26), hence requires A.3-40.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPLITKEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "SPLITKEY.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               COLLATING SEQUENCE IS STD1
               RECORD KEY IS SKEY SOURCE IS KB KA
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IXREC.
           05  KA      PIC X.
           05  KB      PIC X.
           05  KDATA   PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-STAT     PIC XX.
       01  WS-EOF      PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXF
           MOVE "1" TO KA
           MOVE "B" TO KB
           MOVE "ONE" TO KDATA
           WRITE IXREC
           MOVE "2" TO KA
           MOVE "A" TO KB
           MOVE "TWO" TO KDATA
           WRITE IXREC
           MOVE "3" TO KA
           MOVE "C" TO KB
           MOVE "SIX" TO KDATA
           WRITE IXREC
           CLOSE IXF
           OPEN INPUT IXF
           PERFORM UNTIL WS-EOF = "Y"
               READ IXF NEXT RECORD
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY KDATA
               END-READ
           END-PERFORM
           CLOSE IXF
           STOP RUN.
