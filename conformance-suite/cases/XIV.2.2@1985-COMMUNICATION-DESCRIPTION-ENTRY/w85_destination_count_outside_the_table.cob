      *>--- conformance-case
      *> id: w85_destination_count_outside_the_table
      *> rules: [1985-GR-XIV.2.2.4-17, 1985-FMT-XIV.2.2.2,
      *>    1985-SR-XIV.2.2.3-13]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.2.2.4 GR17 and its tables: the status key and
      *> the error keys after SEND, PURGE, ENABLE OUTPUT and
      *> DISABLE OUTPUT. The message control system has no
      *> destination of the names used.
      *> With a count of 2 each statement gives status 20, "one or
      *> more destinations are unknown", and sets the error keys of
      *> the first two destinations to 1; the third is outside the
      *> count and keeps 9 (GR17). With a count of 3 the third is
      *> set too. A count of 0 or 4 is outside the table of 3:
      *> status 30, and no destination is used. The key OK holds XX
      *> before each statement. A compiler whose PURGE or DISABLE
      *> leaves the keys alone shows XX or 999; one that takes the
      *> whole table shows 111.
      *> §1985:XIV.2.2.3 SR13: "In level 2, there is no restriction on
      *> the value of the data item referenced by data-name-1." A
      *> compiler that holds the count to the 1 of level 1 answers the
      *> counts of 2 and 3 with status 30.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSTO85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD XC FOR OUTPUT
           DESTINATION COUNT IS OC
           TEXT LENGTH IS OL
           STATUS KEY IS OK
           DESTINATION TABLE OCCURS 3 TIMES INDEXED BY IX1 IX2
           ERROR KEY IS OE
           SYMBOLIC DESTINATION IS OD.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO OL
           SET IX1 TO 1
           SET IX2 TO 3
           MOVE "SUITE-NONE-1" TO OD (IX1) OD (IX2)
           MOVE "SUITE-NONE-2" TO OD (2)
           MOVE 2 TO OC
           MOVE "9" TO OE (1) OE (2) OE (3)
           MOVE "XX" TO OK
           SEND XC FROM M WITH EMI
           DISPLAY "SEND " OK " " OE (1) OE (2) OE (3)
           MOVE "9" TO OE (1) OE (2) OE (3)
           MOVE "XX" TO OK
           PURGE XC
           DISPLAY "PURGE " OK " " OE (1) OE (2) OE (3)
           MOVE "9" TO OE (1) OE (2) OE (3)
           MOVE "XX" TO OK
           ENABLE OUTPUT XC
           DISPLAY "ENABLE OUTPUT " OK " " OE (1) OE (2) OE (3)
           MOVE "9" TO OE (1) OE (2) OE (3)
           MOVE "XX" TO OK
           DISABLE OUTPUT XC
           DISPLAY "DISABLE OUTPUT " OK " " OE (1) OE (2) OE (3)
           MOVE 3 TO OC
           MOVE "9" TO OE (1) OE (2) OE (3)
           MOVE "XX" TO OK
           SEND XC FROM M WITH EMI
           DISPLAY "SEND " OK " " OE (1) OE (2) OE (3)
           MOVE 0 TO OC
           MOVE "XX" TO OK
           SEND XC FROM M WITH EMI
           DISPLAY "SEND COUNT 0 " OK
           MOVE "XX" TO OK
           PURGE XC
           DISPLAY "PURGE COUNT 0 " OK
           MOVE "XX" TO OK
           ENABLE OUTPUT XC
           DISPLAY "ENABLE OUTPUT COUNT 0 " OK
           MOVE "XX" TO OK
           DISABLE OUTPUT XC
           DISPLAY "DISABLE OUTPUT COUNT 0 " OK
           MOVE 4 TO OC
           MOVE "XX" TO OK
           SEND XC FROM M WITH EMI
           DISPLAY "SEND COUNT 4 " OK
           MOVE "XX" TO OK
           PURGE XC
           DISPLAY "PURGE COUNT 4 " OK
           MOVE "XX" TO OK
           ENABLE OUTPUT XC
           DISPLAY "ENABLE OUTPUT COUNT 4 " OK
           MOVE "XX" TO OK
           DISABLE OUTPUT XC
           DISPLAY "DISABLE OUTPUT COUNT 4 " OK
           STOP RUN.
