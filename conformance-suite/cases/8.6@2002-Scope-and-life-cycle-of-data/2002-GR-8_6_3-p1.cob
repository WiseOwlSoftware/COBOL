      *>--- conformance-case
      *> id: 2002-GR-8_6_3-p1
      *> rules: [2002-GR-8.6.3-p1, 2014-GR-8.6.3-p1, 2014-GR-8.6.3-p4,
      *>    2014-GR-8.6.3-p2,
      *>    2002-GR-8.6.3-p2, 2002-GR-8.6.3-p4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.6.3 p2 (§2014:8.6.3 p2): "Data items, file connectors,
      *> and screen item attributes have two states: initial and
      *> last-used. The initial state of a data item depends on the
      *> presence or absence of a VALUE clause in its data description
      *> entry, the section in which the data item is described, and the
      *> description of the data item." The local-storage item is in its
      *> initial state at each activation, and the working-storage items
      *> are in the last-used state at the second one. WS-P has no VALUE
      *> clause: "data items of class object and class pointer are
      *> initialized to null" (§2002:13.16.61.3 GR4, §2014:13.18.63.3
      *> GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "SUBP"
           CALL "SUBP"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CNT PIC 9 VALUE 0.
       01 WS-ED  PIC Z9.
       01 LS-ED  PIC Z9.
      *> No VALUE clause: its description, class pointer, gives NULL.
       01 WS-P   USAGE POINTER.
       LOCAL-STORAGE SECTION.
       01 LS-CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO WS-CNT
           ADD 1 TO LS-CNT
           MOVE WS-CNT TO WS-ED
           MOVE LS-CNT TO LS-ED
           DISPLAY "WS=" WS-ED " LS=" LS-ED
           IF WS-P = NULL
               DISPLAY "POINTER NULL"
           ELSE
               DISPLAY "POINTER SET"
           END-IF
           SET WS-P TO ADDRESS OF WS-CNT
           EXIT PROGRAM.
       END PROGRAM SUBP.
