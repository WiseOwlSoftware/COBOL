      *>--- conformance-case
      *> id: 2002-GR-14_8_35_3-5-2
      *> rules: [2002-GR-14.8.35.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.3 GR5: the length of an alphanumeric, bit or
      *> national group with a table "is determined as specified in
      *> 13.16.36, OCCURS clause. If the length of the conditional
      *> variable is zero, the SET statement leaves it unchanged." G,
      *> B and N have a table with 0 to 5 occurrences. With 3 of them
      *> the literal repeated is ABA, 101 or CDC; the elements beyond
      *> keep what they had. With none, SET changes nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 5.
       01 G.
          88 G-ALL VALUE ALL "AB".
          05 GT PIC X OCCURS 0 TO 5 TIMES DEPENDING ON K.
       01 KB PIC 9 VALUE 5.
       01 B GROUP-USAGE IS BIT.
          88 B-ALL VALUE ALL B"10".
          05 BT PIC 1 OCCURS 0 TO 5 TIMES DEPENDING ON KB.
       01 KN PIC 9 VALUE 5.
       01 N GROUP-USAGE IS NATIONAL.
          88 N-ALL VALUE ALL N"CD".
          05 NT PIC N OCCURS 0 TO 5 TIMES DEPENDING ON KN.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "VWXYZ" TO G
           MOVE B"00000" TO B
           MOVE N"VWXYZ" TO N
           MOVE 0 TO K KB KN
           SET G-ALL TO TRUE
           SET B-ALL TO TRUE
           SET N-ALL TO TRUE
           MOVE 5 TO K KB KN
           IF G = "VWXYZ"
               DISPLAY "ALPHANUMERIC, LENGTH 0 OK"
           ELSE
               DISPLAY "ALPHANUMERIC, LENGTH 0 WRONG"
           END-IF
           IF B = B"00000"
               DISPLAY "BIT, LENGTH 0 OK"
           ELSE
               DISPLAY "BIT, LENGTH 0 WRONG"
           END-IF
           IF N = N"VWXYZ"
               DISPLAY "NATIONAL, LENGTH 0 OK"
           ELSE
               DISPLAY "NATIONAL, LENGTH 0 WRONG"
           END-IF
           MOVE 3 TO K KB KN
           SET G-ALL TO TRUE
           SET B-ALL TO TRUE
           SET N-ALL TO TRUE
           MOVE 5 TO K KB KN
           IF G = "ABAYZ"
               DISPLAY "ALPHANUMERIC, LENGTH 3 OK"
           ELSE
               DISPLAY "ALPHANUMERIC, LENGTH 3 WRONG"
           END-IF
           IF B = B"10100"
               DISPLAY "BIT, LENGTH 3 OK"
           ELSE
               DISPLAY "BIT, LENGTH 3 WRONG"
           END-IF
           IF N = N"CDCYZ"
               DISPLAY "NATIONAL, LENGTH 3 OK"
           ELSE
               DISPLAY "NATIONAL, LENGTH 3 WRONG"
           END-IF
           STOP RUN.
