      *>--- conformance-case
      *> id: suite14_dynamic_tables_of_group_elements_moved
      *> rules: [GR-14.6.9.2-p4, GR-8.5.1.12.1-p1, GR-8.5.1.12.3-p2,
      *>    GR-8.5.1.12.3-p4, 2014-GR-8.5.1.6.3.5.1-p4,
      *>    2014-GR-8.5.1.9-p1, 2014-GR-8.5.1.9.2-p2,
      *>    2014-GR-8.5.1.9.2-p4, GR-8.5.1.12.3-p3,
      *>    2014-GR-8.5.1.9.2-p3, 2014-GR-8.5.1.6.3.5.1-1,
      *>    GR-14.6.9.2-1]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:8.5.1.9 p1: "A variable-length group is a group item
      *> whose data description has at least one dynamic-length
      *> elementary item or dynamic-capacity table as a subordinate
      *> item." The three groups may be moved and compared because
      *> they are compatible.
      *> §2014:8.5.1.9.2 p2: "Two corresponding tables match when the
      *> byte length of their elements is equal and their elements are
      *> compatible." The elements are fixed-length groups of equal
      *> length with unlike items, which are always compatible
      *> (§2014:8.5.1.9 p4).
      *> §2014:8.5.1.9.2 p4: "Dynamic-capacity tables that match each
      *> other are each considered to be the length of a single
      *> element of that table." The first tables have capacities 3
      *> and 1 when the MOVE begins; the second tables correspond all
      *> the same. Were a capacity counted, they would stand at unlike
      *> positions and the MOVE would not be allowed.
      *> §2014:8.5.1.6.3.5.1 p4: "Correspondingly numbered elements
      *> are moved according to the rules of the MOVE statement": as
      *> group items, with no regard to their parts, so ABCD received
      *> by items of 1 and 3 characters is A and BCD. The receiving
      *> tables take the sender's capacities. The tables of the last
      *> group are of fixed capacity: the third element of the first
      *> is not moved and the third of the second is space filled
      *> (§2014:8.5.1.6.3.5.1 GR1, GR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DYMOV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 T1 OCCURS DYNAMIC CAPACITY IN C1.
             10 T1A PIC X(2).
             10 T1B PIC X(2).
          05 T2 OCCURS DYNAMIC CAPACITY IN C2.
             10 T2A PIC X(3).
          05 E1 PIC X(2).
       01 G2.
          05 U1 OCCURS DYNAMIC CAPACITY IN D1.
             10 U1A PIC X.
             10 U1B PIC X(3).
          05 U2 OCCURS DYNAMIC CAPACITY IN D2.
             10 U2A PIC X.
             10 U2B PIC X(2).
          05 E2 PIC X(2).
       01 F2.
          05 V1 OCCURS 2.
             10 V1A PIC X(4).
          05 V2 OCCURS 3.
             10 V2A PIC X(3).
          05 EV PIC X(2).
       01 C-ED PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO T1 (1)
           MOVE "EFGH" TO T1 (2)
           MOVE "IJKL" TO T1 (3)
           MOVE "MNO" TO T2 (1)
           MOVE "PQR" TO T2 (2)
           MOVE "YZ" TO E1
           MOVE "----" TO U1 (1)
           MOVE "---" TO U2 (4)
           MOVE G1 TO G2
           MOVE D1 TO C-ED
           DISPLAY "CAPACITY" C-ED
           DISPLAY U1A (1) " " U1B (1)
           DISPLAY U1A (2) " " U1B (2)
           DISPLAY U1A (3) " " U1B (3)
           MOVE D2 TO C-ED
           DISPLAY "CAPACITY" C-ED
           DISPLAY U2A (1) " " U2B (1)
           DISPLAY U2A (2) " " U2B (2)
           DISPLAY E2
           IF G1 = G2 DISPLAY "EQUAL" ELSE DISPLAY "NOT EQUAL" END-IF
           MOVE G1 TO F2
           DISPLAY V1A (1) " " V1A (2)
           DISPLAY V2A (1) " " V2A (2) " [" V2A (3) "]"
           DISPLAY EV
           STOP RUN.
