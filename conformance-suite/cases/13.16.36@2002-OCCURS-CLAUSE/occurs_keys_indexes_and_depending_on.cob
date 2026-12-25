      *>--- conformance-case
      *> id: occurs_keys_indexes_and_depending_on
      *> rules: [2002-SR-13.16.36.2-3, 2002-SR-13.16.36.2-4,
      *>    2002-SR-13.16.36.2-5, 2002-SR-13.16.36.2-6,
      *>    2002-SR-13.16.36.2-7, 2002-GR-13.16.36.3-3,
      *>    2002-SR-13.16.36.2-9, 2002-SR-13.16.36.2-15,
      *>    2002-SR-13.16.36.2-16, 2002-SR-13.16.36.2-18,
      *>    2002-SR-8.4.1.2.2-5, FMT-13.18.38.2,
      *>    GR-13.18.38.4-3, 2014-GR-13.18.38.3-3,
      *>    2014-SR-13.18.38.2-3, SR-13.18.38.3-3,
      *>    2014-SR-13.18.38.2-6, SR-13.18.38.3-6, SR-13.18.38.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The forms of §2002:13.16.36.2 in one record.
      *> SR3: the key TS is the entry itself, GK, MK1 and MK2 are
      *> subordinate to theirs. SR4: GK is in a group GG that has
      *> no OCCURS clause. SR5: each key is written without a
      *> subscript. SR6: TS has an OCCURS clause and is a key,
      *> being the subject of the entry. SR7: an index-name as a
      *> subscript, in PERFORM VARYING (D1), in SEARCH VARYING
      *> (D2), in SET (D3) and in a relation (D4, D5).
      *> GR3: SORT orders TG descending by GK (B0) and TM ascending
      *> by MK1, then MK2 (C1); SEARCH ALL finds the occurrence
      *> with a value (A1, B1, C2) and no occurrence when there is
      *> none (A2, B2). Ascending order of TG gives ABCD; MK2
      *> before MK1 gives 20 21 19.
      *> SR9: seven levels; the one Z is occurrence 2 1 2 1 2 1 2,
      *> the 22nd of the 64 characters of L1(2): 1 + 0 + 16 + 0 + 4
      *> + 0 + 1.
      *> SR15, SR16, SR18: 0 TO 5 DEPENDING ON an integer that is
      *> before the table: the group is AB with 2 occurrences,
      *> empty with 0 and 3 long with 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCTBL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W     PIC 9.
       01 WSUM  PIC 99.
       01 WX    PIC X(5).
       01  W-E PIC X.
       01  MK1-E1 PIC X.
       01  MK2-E1 PIC X.
       01  MK1-E2 PIC X.
       01  MK2-E2 PIC X.
       01  MK1-E3 PIC X.
       01  MK2-E3 PIC X.
       01  WSUM-E PIC Z9.
       01 TABREC.
          05 TS PIC 9 OCCURS 4 ASCENDING KEY IS TS INDEXED BY XS XS2.
          05 TG OCCURS 4 DESCENDING KEY IS GK INDEXED BY XG.
             10 GG.
                15 GK PIC X.
             10 GV PIC X.
          05 TM OCCURS 3 ASCENDING KEY IS MK1 MK2 INDEXED BY XM.
             10 MK1 PIC 9.
             10 MK2 PIC 9.
          05 L1 OCCURS 2.
           10 L2 OCCURS 2.
            15 L3 OCCURS 2.
             20 L4 OCCURS 2.
              25 L5 OCCURS 2.
               30 L6 OCCURS 2.
                35 L7 PIC X OCCURS 2.
          05 CNT PIC 9.
          05 TVG.
             10 TV PIC X OCCURS 0 TO 5 DEPENDING ON CNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO TS(1) MOVE 3 TO TS(2)
           MOVE 5 TO TS(3) MOVE 7 TO TS(4)
           SEARCH ALL TS
               AT END DISPLAY "A1 NONE"
               WHEN TS(XS) = 5
                   SET W TO XS
                   MOVE W TO W-E
                   DISPLAY "A1 " W-E
           END-SEARCH
           SEARCH ALL TS
               AT END DISPLAY "A2 NONE"
               WHEN TS(XS) = 4
                   DISPLAY "A2 FOUND"
           END-SEARCH
           MOVE "B" TO GK(1) MOVE "R" TO GV(1)
           MOVE "D" TO GK(2) MOVE "P" TO GV(2)
           MOVE "A" TO GK(3) MOVE "S" TO GV(3)
           MOVE "C" TO GK(4) MOVE "Q" TO GV(4)
           SORT TG
           DISPLAY "B0 " GK(1) GK(2) GK(3) GK(4) " "
                   GV(1) GV(2) GV(3) GV(4)
           SEARCH ALL TG
               AT END DISPLAY "B1 NONE"
               WHEN GK(XG) = "B"
                   DISPLAY "B1 " GV(XG)
           END-SEARCH
           SEARCH ALL TG
               AT END DISPLAY "B2 NONE"
               WHEN GK(XG) = "E"
                   DISPLAY "B2 FOUND"
           END-SEARCH
           MOVE 2 TO MK1(1) MOVE 1 TO MK2(1)
           MOVE 1 TO MK1(2) MOVE 9 TO MK2(2)
           MOVE 2 TO MK1(3) MOVE 0 TO MK2(3)
           SORT TM
           MOVE MK1 (1) TO MK1-E1
           MOVE MK2 (1) TO MK2-E1
           MOVE MK1 (2) TO MK1-E2
           MOVE MK2 (2) TO MK2-E2
           MOVE MK1 (3) TO MK1-E3
           MOVE MK2 (3) TO MK2-E3
           DISPLAY "C1 " MK1-E1 MK2-E1 " " MK1-E2 MK2-E2 " "
                   MK1-E3 MK2-E3
           SEARCH ALL TM
               AT END DISPLAY "C2 NONE"
               WHEN MK1(XM) = 2 AND MK2(XM) = 1
                   SET W TO XM
                   MOVE W TO W-E
                   DISPLAY "C2 " W-E
           END-SEARCH
           MOVE 0 TO WSUM
           PERFORM VARYING XS FROM 1 BY 1 UNTIL XS > 4
               ADD TS(XS) TO WSUM
           END-PERFORM
           MOVE WSUM TO WSUM-E
           DISPLAY "D1 " WSUM-E
           SET XS2 TO 1
           SEARCH TS VARYING XS2
               AT END DISPLAY "D2 NONE"
               WHEN TS(XS2) = 7
                   SET W TO XS2
                   MOVE W TO W-E
                   DISPLAY "D2 " W-E
           END-SEARCH
           SET XS TO 2
           SET XS UP BY 1
           SET W TO XS
           MOVE W TO W-E
           DISPLAY "D3 " W-E
           IF XS = 3
               DISPLAY "D4 EQ"
           ELSE
               DISPLAY "D4 NE"
           END-IF
           IF XS < XS2
               DISPLAY "D5 LT"
           ELSE
               DISPLAY "D5 GE"
           END-IF
           MOVE SPACES TO L1(1) L1(2)
           MOVE "Z" TO L7(2 1 2 1 2 1 2)
           DISPLAY "E1 " L7(2 1 2 1 2 1 2) "[" L7(1 2 1 2 1 2 1) "]"
           MOVE 0 TO WSUM
           INSPECT L1(1) TALLYING WSUM FOR ALL "Z"
           MOVE WSUM TO WSUM-E
           DISPLAY "E2 " WSUM-E
           DISPLAY "E3 " L1(2)(22:1)
           MOVE 5 TO CNT
           MOVE "ABCDE" TO TVG
           MOVE 2 TO CNT
           MOVE TVG TO WX
           DISPLAY "F1 [" WX "]"
           MOVE 0 TO CNT
           MOVE TVG TO WX
           DISPLAY "F2 [" WX "]"
           MOVE 3 TO CNT
           MOVE FUNCTION LENGTH(TVG) TO W
           MOVE W TO W-E
           DISPLAY "F3 " W-E
           STOP RUN.
