      *>--- conformance-case
      *> id: GR-14_9_20_4-10
      *> rules: [GR-14.9.20.4-10, 2014-GR-14.9.19.3-9]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.4 GR10 (§2014:14.9.19.3 GR9): in a group that
      *> contains a dynamic-capacity table, "all the elements of the
      *> table up to current capacity, if any, are initialized, whether
      *> or not the INITIALIZED phrase is present in the OCCURS clause,
      *> and the current capacity of the table is left unchanged".
      *> Each table has three elements with a content of their own.
      *> INITIALIZE gives them spaces and zeros, and the capacity is
      *> still 3. The second table has the INITIALIZED phrase, and its
      *> item has the value vv: a statement without the VALUE phrase
      *> gives it spaces, not vv.
      *> Fails if an element keeps its content, if the capacity changes,
      *> or if the elements of the second table are left as INITIALIZED
      *> makes them.
      *> The table of GRP3 has no element: its capacity is the minimum,
      *> 0. "If any" leaves nothing to initialize in it: G3-H becomes
      *> spaces and the capacity is still 0. Fails if INITIALIZE sends
      *> to a first element, which creates it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNINIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 G-NAME PIC X(4).
          05 TBL OCCURS DYNAMIC CAPACITY IN TBL-CAP TO 10.
             10 T-A PIC X(3).
             10 T-N PIC 99.
       01 GRP2.
          05 TBL2 OCCURS DYNAMIC CAPACITY IN TBL2-CAP TO 9
                INITIALIZED.
             10 T2-A PIC X(2) VALUE "vv".
       01 GRP3.
          05 G3-H PIC X(2) VALUE "hh".
          05 T3 PIC X(2) OCCURS DYNAMIC CAPACITY IN T3-CAP
                FROM 0 TO 9.
       01 WS-CAP PIC 99.
       01 IX PIC 99.
       01  WS-CAP-E PIC Z9.
       01  IX-E PIC Z9.
       01  T-N-E1 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "NAME" TO G-NAME
           MOVE "AAA" TO T-A (1)
           MOVE 11 TO T-N (1)
           MOVE "BBB" TO T-A (2)
           MOVE 22 TO T-N (2)
           MOVE "CCC" TO T-A (3)
           MOVE 33 TO T-N (3)
           MOVE TBL-CAP TO WS-CAP
           MOVE WS-CAP TO WS-CAP-E
           DISPLAY "BEFORE CAP=" WS-CAP-E
           INITIALIZE GRP
           MOVE TBL-CAP TO WS-CAP
           MOVE WS-CAP TO WS-CAP-E
           DISPLAY "AFTER CAP=" WS-CAP-E
           DISPLAY "NAME=[" G-NAME "]"
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > WS-CAP
              MOVE IX TO IX-E
              MOVE T-N (IX) TO T-N-E1
              DISPLAY "E" IX-E "=[" T-A (IX) "]" T-N-E1
           END-PERFORM
           MOVE "aa" TO T2-A (1)
           MOVE "bb" TO T2-A (2)
           MOVE "cc" TO T2-A (3)
           INITIALIZE GRP2
           MOVE TBL2-CAP TO WS-CAP-E
           DISPLAY "INITIALIZED CAP=" WS-CAP-E "=[" T2-A (1) "]["
               T2-A (2) "][" T2-A (3) "]"
           INITIALIZE GRP3
           MOVE T3-CAP TO WS-CAP-E
           DISPLAY "EMPTY CAP=" WS-CAP-E " [" G3-H "]"
           STOP RUN.
