      *>--- conformance-case
      *> id: 2002-GR-12_3_4_12_3-2
      *> rules: [2002-GR-12.3.4.12.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.12.3 GR2 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPLITKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "SPLITKEY.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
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
