      *>--- conformance-case
      *> id: pb8332_dynamic_length_items_in_group_move
      *> rules: [GR-14.9.25.4-9, GR-14.6.9.2-2, GR-14.6.9.3-p2,
      *>    GR-8.8.4.2.17-p1, 2014-GR-14.6.9-2, 2014-GR-8.5.1.9-2]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the group moves carry the bytes of national items,
      *> whose representation is the implementor's (13.18.60.4 GR6).
      *>
      *> kb/Work PB8332: dynamic-length items, alphanumeric and
      *> national, beside national items in groups that are moved and
      *> compared.
      *>
      *> ISO 14.9.25.4 GR9a moves a dynamic-length item to the one that
      *> corresponds to it (8.5.1.12.2: "they start at the same relative
      *> byte positions"), so its content and its length arrive whatever
      *> the receiver held (1), and what stands between the items goes
      *> to its own positions.
      *>
      *> 2 and 3: 8.8.4.2.17 compares with the current length, and the
      *> shorter content is extended with spaces, national ones for a
      *> national item. 4: an element the sending table lacks is space
      *> filled, and GR9b sets a dynamic-length item so filled to
      *> length zero; its national item is equal to SPACES. 5: the
      *> groups are equal, and unequal once the third element holds a
      *> character. 6 is the reverse move.
      *>
      *> FUNCTION LENGTH of a dynamic-length item is its "current length
      *> ... in bytes" (15.50.4 RV6), two for each national position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8332D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A.
          05 AP PIC N USAGE NATIONAL VALUE N"p".
          05 AD PIC N DYNAMIC LENGTH LIMIT 9 USAGE NATIONAL.
          05 AM PIC N(2) USAGE NATIONAL VALUE N"mm".
          05 AE PIC X DYNAMIC LENGTH LIMIT 9.
          05 AZ PIC X VALUE "Z".
       01 B.
          05 BP PIC N USAGE NATIONAL.
          05 BD PIC N DYNAMIC LENGTH LIMIT 20 USAGE NATIONAL.
          05 BM PIC N(2) USAGE NATIONAL.
          05 BE PIC X DYNAMIC LENGTH LIMIT 20.
          05 BZ PIC X.
          05 BN PIC N(2) USAGE NATIONAL.
       01 C.
          05 CT OCCURS DYNAMIC CAPACITY IN CC FROM 1 TO 6.
             10 CN PIC N USAGE NATIONAL.
             10 CD PIC N DYNAMIC LENGTH LIMIT 9 USAGE NATIONAL.
             10 CX PIC X DYNAMIC LENGTH LIMIT 9.
          05 CZ PIC X VALUE "Z".
       01 D.
          05 DT OCCURS 3.
             10 DN PIC N USAGE NATIONAL.
             10 DD PIC N DYNAMIC LENGTH LIMIT 9 USAGE NATIONAL.
             10 DX PIC X DYNAMIC LENGTH LIMIT 9.
          05 DZ PIC X.
       01 N PIC 9.
       01 M PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"abc" TO AD. MOVE "wxyz" TO AE.
           MOVE N"longer" TO BD. MOVE "e" TO BE. MOVE N"--" TO BN.
           MOVE A TO B.
           MOVE FUNCTION LENGTH (BD) TO N.
           MOVE FUNCTION LENGTH (BE) TO M.
           IF BP = N"p" AND BD = N"abc" AND BM = N"mm" AND BZ = "Z"
              AND BN = SPACES DISPLAY "1 " BE N M ELSE DISPLAY "1 ?".
           MOVE N"abc  " TO BD. MOVE "wxyz " TO BE.
           IF A = B AND B = A DISPLAY "2 EQUAL" ELSE DISPLAY "2 ?".
           MOVE N"abc !" TO BD.
           IF A = B DISPLAY "3 ?" ELSE DISPLAY "3 UNEQUAL".
           SET CC TO 2.
           MOVE N"n" TO CN (1) CN (2). MOVE N"dy" TO CD (1).
           MOVE N"dyna" TO CD (2). MOVE "x" TO CX (1) CX (2).
           MOVE N"-" TO DN (3). MOVE N"---" TO DD (3).
           MOVE "---" TO DX (3).
           MOVE C TO D.
           MOVE FUNCTION LENGTH (DD (3)) TO N.
           MOVE FUNCTION LENGTH (DX (3)) TO M.
           IF DD (1) = N"dy" AND DD (2) = N"dyna" AND DN (2) = N"n"
              AND DN (3) = SPACES AND DX (2) = "x" AND DZ = "Z"
              DISPLAY "4 " N M ELSE DISPLAY "4 ?".
           IF C = D AND D = C DISPLAY "5 EQUAL" ELSE DISPLAY "5 ?".
           MOVE N"q" TO DD (3).
           IF C = D DISPLAY "5 ?" ELSE DISPLAY "5 UNEQUAL".
           MOVE D TO C. MOVE CC TO N.
           MOVE FUNCTION LENGTH (CD (2)) TO M.
           IF CD (3) = N"q" AND CN (3) = SPACES AND C = D
              DISPLAY "6 " N M ELSE DISPLAY "6 ?".
           STOP RUN.
