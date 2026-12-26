      *>--- conformance-case
      *> id: 2002-GR-14_8_3_3-3
      *> rules: [2002-GR-14.8.3.3-3, 2014-GR-14.9.3.3-3, GR-14.9.3.4-3,
      *>    2002-FMT-14.8.3.1, 2014-FMT-14.9.3.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.3.3 GR3 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: GR3:
      *> "If a data description entry subordinate to data-name-1
      *> contains an OCCURS DEPENDING ON clause, the maximum length of
      *> the record is allocated."; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> The amount is "the number of bytes required to hold an item as
      *> described by data-name-1": NREC has 20 national characters,
      *> which are more bytes than character positions. Two areas are
      *> filled one after the other and each is read back whole. A
      *> compiler that counts character positions gives half the
      *> storage: the store fails or changes the other area.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCMAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N   PIC 99 VALUE 1.
       01 WS-I   PIC 999.
       01 P1     USAGE POINTER.
       01 P2     USAGE POINTER.
       01 REC    BASED.
          05 R-HDR PIC X(4).
          05 R-TAB PIC X(3) OCCURS 1 TO 10 DEPENDING ON WS-N.
       01 NREC   BASED.
          05 NT PIC N(20).
       PROCEDURE DIVISION.
       MAIN-PARA.
           ALLOCATE REC RETURNING P1
           ALLOCATE REC RETURNING P2
           SET ADDRESS OF REC TO P1
           MOVE "HDR1" TO R-HDR
           SET ADDRESS OF REC TO P2
           MOVE "HDR2" TO R-HDR
           MOVE 10 TO WS-N
           SET ADDRESS OF REC TO P1
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 10
              MOVE WS-I TO R-TAB (WS-I)
           END-PERFORM
           SET ADDRESS OF REC TO P2
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 10
              MOVE "BBB" TO R-TAB (WS-I)
           END-PERFORM
           SET ADDRESS OF REC TO P1
           DISPLAY R-HDR
           DISPLAY R-TAB (1) R-TAB (10)
           SET ADDRESS OF REC TO P2
           DISPLAY R-HDR
           DISPLAY R-TAB (1) R-TAB (10)
           FREE P1
           FREE P2
           ALLOCATE NREC RETURNING P1
           ALLOCATE NREC RETURNING P2
           SET ADDRESS OF NREC TO P1
           MOVE ALL N"A" TO NT
           SET ADDRESS OF NREC TO P2
           MOVE ALL N"B" TO NT
           SET ADDRESS OF NREC TO P1
           IF NT = ALL N"A" DISPLAY "FIRST WHOLE" END-IF
           SET ADDRESS OF NREC TO P2
           IF NT = ALL N"B" DISPLAY "SECOND WHOLE" END-IF
           FREE P1
           FREE P2
           STOP RUN.
