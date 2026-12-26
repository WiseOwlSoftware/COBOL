      *>--- conformance-case
      *> id: suite14_byte_length_arguments_and_groups
      *> rules: [FMT-15.14.2, AR-15.14.3-1, RV-15.14.4-5,
      *>    RV-15.14.4-6, RV-15.14.4-7, 2014-FMT-15.13.1,
      *>    2014-AR-15.13.2-1, 2014-RV-15.13.3-5, 2014-RV-15.13.3-6,
      *>    2014-RV-15.13.3-7, RV-15.6-T21.8, 2014-RV-15.6-T22.7]
      *> accept: {from: 2014}
      *> requires: [A.3-15, A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:15.13.2 AR1: "Argument-1 shall be an alphanumeric or
      *> national literal, a based entry, a type-name, or a data item
      *> of any class or category." How many bytes a character takes
      *> is the implementor's (§2014:8.1.1 GR1), so every length is
      *> compared with that of the literals "A" and N"A".
      *> §2014:15.13.3 RV5: "If argument-1 is a dynamic-length
      *> elementary item, the current length of argument-1 in bytes is
      *> returned."
      *> §2014:15.13.3 RV6: the length of a variable-length group is
      *> the sum of its fixed items, the current lengths of its
      *> dynamic-length items and the lengths of its dynamic-capacity
      *> tables at their current capacity: 4 + 3 * 2 + 3 = 13, then 4
      *> + 1 * 2 + 5 = 11. H has two items of each kind, one of them in
      *> a subordinate group: 3 + 2 fixed, 2 + 4 of dynamic length, and
      *> the tables 2 * 2 + 3 * 3, which is 24. One item of a kind left
      *> out, or the subordinate group, gives another sum.
      *> J has a national item of dynamic length, 3 characters long: it
      *> counts its bytes (RV5), not its characters.
      *> §2014:15.13.3 RV7: with PHYSICAL the value is either that of
      *> the function without it or the length of the implementor's
      *> pointer. Before and after the group changes, one of the two
      *> holds: both values are those without PHYSICAL, or both are
      *> the same.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BYLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-X TYPEDEF PIC X(6).
       01 X4 PIC X(4).
       01 B7 PIC X(7) BASED.
       01 BN PIC 9(4) USAGE BINARY.
       01 IX USAGE INDEX.
       01 PT USAGE POINTER.
       01 DX PIC X DYNAMIC LENGTH.
       01 DN PIC N DYNAMIC LENGTH.
       01 G.
          05 GF PIC X(4).
          05 GT PIC X(2) OCCURS DYNAMIC CAPACITY IN GC.
          05 GD PIC X DYNAMIC LENGTH.
       01 H.
          05 HA PIC X(3).
          05 HG.
             10 HB PIC X(2).
             10 HD1 PIC X DYNAMIC LENGTH.
          05 HD2 PIC X DYNAMIC LENGTH.
          05 HT PIC X(2) OCCURS DYNAMIC CAPACITY IN HC.
          05 HU PIC X(3) OCCURS DYNAMIC CAPACITY IN HE.
       01 J.
          05 JF PIC X(2).
          05 JN PIC N DYNAMIC LENGTH.
       01 XB PIC 9(4).
       01 NB PIC 9(4).
       01 L1 PIC 9(4).
       01 L2 PIC 9(4).
       01 P1 PIC 9(4).
       01 P2 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION BYTE-LENGTH ("A") TO XB
           MOVE FUNCTION BYTE-LENGTH (N"A") TO NB
           IF XB > 0 AND NB >= XB DISPLAY "LITERALS"
           ELSE DISPLAY "LITERALS DIFFER" END-IF
           IF FUNCTION BYTE-LENGTH (X4) = 4 * XB DISPLAY "ITEM"
           ELSE DISPLAY "ITEM DIFFERS" END-IF
           IF FUNCTION BYTE-LENGTH (B7) = 7 * XB DISPLAY "BASED"
           ELSE DISPLAY "BASED DIFFERS" END-IF
           IF FUNCTION BYTE-LENGTH (T-X) = 6 * XB DISPLAY "TYPE"
           ELSE DISPLAY "TYPE DIFFERS" END-IF
           IF FUNCTION BYTE-LENGTH (BN) > 0
               AND FUNCTION BYTE-LENGTH (IX) > 0
               AND FUNCTION BYTE-LENGTH (PT) > 0
               DISPLAY "OTHER CLASSES"
           ELSE DISPLAY "OTHER CLASSES DIFFER" END-IF
           MOVE "HELLO" TO DX
           MOVE N"ABC" TO DN
           IF FUNCTION BYTE-LENGTH (DX) = 5 * XB
               AND FUNCTION BYTE-LENGTH (DN) = 3 * NB
               DISPLAY "DYNAMIC 5 AND 3"
           ELSE DISPLAY "DYNAMIC DIFFERS" END-IF
           MOVE "HI" TO DX
           IF FUNCTION BYTE-LENGTH (DX) = 2 * XB
               DISPLAY "DYNAMIC 2"
           ELSE DISPLAY "DYNAMIC DIFFERS" END-IF
           MOVE "F" TO GF
           SET GC TO 3
           MOVE "abc" TO GD
           MOVE FUNCTION BYTE-LENGTH (G) TO L1
           MOVE FUNCTION BYTE-LENGTH (G PHYSICAL) TO P1
           SET GC TO 1
           MOVE "abcde" TO GD
           MOVE FUNCTION BYTE-LENGTH (G) TO L2
           MOVE FUNCTION BYTE-LENGTH (G PHYSICAL) TO P2
           IF L1 = 13 * XB AND L2 = 11 * XB DISPLAY "GROUP 13 AND 11"
           ELSE DISPLAY "GROUP DIFFERS" END-IF
           IF (P1 = L1 AND P2 = L2) OR (P1 = P2 AND P1 > 0)
               DISPLAY "PHYSICAL"
           ELSE DISPLAY "PHYSICAL DIFFERS" END-IF
           MOVE "F" TO HA
           MOVE "G" TO HB
           MOVE "ab" TO HD1
           MOVE "wxyz" TO HD2
           SET HC TO 2
           SET HE TO 3
           IF FUNCTION BYTE-LENGTH (H) = 24 * XB
               DISPLAY "TWO OF EACH KIND 24"
           ELSE DISPLAY "TWO OF EACH KIND DIFFER" END-IF
           MOVE "F" TO JF
           MOVE N"ABC" TO JN
           IF FUNCTION BYTE-LENGTH (J) = 2 * XB + 3 * NB
               DISPLAY "NATIONAL IN A GROUP"
           ELSE DISPLAY "NATIONAL IN A GROUP DIFFERS" END-IF
           STOP RUN.
