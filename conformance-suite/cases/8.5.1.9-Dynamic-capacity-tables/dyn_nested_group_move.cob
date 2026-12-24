*>--- conformance-case
*> id: dyn_nested_group_move
*> rules: [GR-8.5.1.9.1-1, SR-8.5.1.11.3-p1, GR-8.5.1.9.1-p2]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*> portable: unverified
*>---
      *> OCCURS DYNAMIC review #1 regression (data-model D9; ISO 8.5.1.9.3): a whole-GROUP receiving MOVE into a group
      *> nested BELOW the dynamic level must grow the table through the RECEIVING accessor (RefReceiving), NOT the
      *> sending one (RefSending drops an out-of-capacity write into benign scratch = silent data loss). FROM 2:
      *> MOVE to G(5) grows ELEM to 5 and the value lands. B holds the two SPACES the group MOVE leaves in it
      *> (14.9.25.4 GR4, "without consideration for the individual elementary or group items"), as it does in a
      *> fixed table; it read back 00 while a dynamic element's numeric member had a native carrier (kb/Work PB1939).
*> Fails if the table is addressed as one contiguous block of its first capacity, so that the element made by the
*> MOVE is not found, or the MOVE does not raise the capacity.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYN-NESTED-GROUP-MOVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED PIC ZZ9.
       01 T.
          05 ELEM OCCURS DYNAMIC CAPACITY IN CAP FROM 2.
             10 G.
                15 A PIC X(3).
                15 B PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB7" TO G (5).
           MOVE CAP TO ED.
           DISPLAY "CAP=[" ED "]".
           DISPLAY "A5=[" A OF G (5) "]".
           DISPLAY "B5=[" G (5) (4:2) "]".
           STOP RUN.
