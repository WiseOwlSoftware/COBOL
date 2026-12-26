      *>--- conformance-case
      *> id: 2002-GR-14_8_45_3-3
      *> rules: [2002-GR-14.8.45.3-3, 2014-GR-14.9.45.3-6,
      *>    2014-GR-14.9.45.3-3, GR-14.9.49.4-3, 2002-FMT-14.8.45.1,
      *>    2002-GR-14.8.45.3-12, 2014-GR-14.9.45.3-12,
      *>    2002-FMT-14.8.44.1, 2014-FMT-14.9.44.1,
      *>    2002-GR-14.8.45.3-6, GR-14.9.49.4-12, 2002-GR-14.8.44.3-16,
      *>    2014-GR-14.9.44.3-16, GR-14.9.48.4-16]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-36, A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.8.45.3 GR3 (USE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O-AT-END CHECKING ON
       >>TURN EC-OVERFLOW-UNSTRING CHECKING ON
       >>TURN EC-RANGE-SEARCH-NO-MATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1TIER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "p1-tier1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "p1-tier2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F3 ASSIGN TO "p1-tier3.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F4 ASSIGN TO "p1-tier4.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(3).
       FD F2.
       01 F2-REC PIC X(3).
       FD F3.
       01 F3-REC PIC X(3).
       FD F4.
       01 F4-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-SRC PIC X(8) VALUE "AB,CD,EF".
       01 R1 PIC X(2).
       01 R2 PIC X(2).
       01 WS-TAB.
          05 WS-T PIC X OCCURS 3 INDEXED BY TX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-G1 SECTION.
           USE AFTER EC EC-ALL.
       D-G1-P.
           DISPLAY "TIER-G1".
       D-G2 SECTION.
           USE AFTER EC EC-ALL.
       D-G2-P.
           DISPLAY "TIER-G2".
       D-F SECTION.
           USE AFTER EC EC-OVERFLOW.
       D-F-P.
           DISPLAY "TIER-F".
       D-E SECTION.
           USE AFTER EC EC-I-O-AT-END.
       D-E-P.
           DISPLAY "TIER-E".
       D-D SECTION.
           USE AFTER EC EC-I-O FILE F2.
       D-D-P.
           DISPLAY "TIER-D".
       D-C4 SECTION.
           USE AFTER EC EC-I-O-AT-END FILE F4.
       D-C4-P.
           DISPLAY "TIER-C4".
       D-B SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON I-O.
       D-B-P.
           DISPLAY "TIER-B".
       D-C SECTION.
           USE AFTER EC EC-I-O-AT-END FILE F1.
       D-C-P.
           DISPLAY "TIER-C".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1 F2 F3.
           WRITE F1-REC FROM "AAA".
           WRITE F2-REC FROM "BBB".
           WRITE F3-REC FROM "CCC".
           CLOSE F1 F2 F3.
           OPEN INPUT F1 F2 F3.
           READ F1.
           READ F1.
           DISPLAY "AFTER-F1".
           READ F2.
           READ F2.
           DISPLAY "AFTER-F2".
           READ F3.
           READ F3.
           DISPLAY "AFTER-F3".
           CLOSE F1 F2 F3.
           OPEN OUTPUT F4.
           WRITE F4-REC FROM "DDD".
           CLOSE F4.
           OPEN I-O F4.
           READ F4.
           READ F4.
           DISPLAY "AFTER-F4".
           CLOSE F4.
           UNSTRING WS-SRC DELIMITED BY "," INTO R1 R2
               NOT ON OVERFLOW DISPLAY "NOT-OVF"
           END-UNSTRING.
           DISPLAY "AFTER-UNS=[" R1 "][" R2 "]".
           MOVE "XYZ" TO WS-TAB.
           SET TX TO 1.
           SEARCH WS-T
               WHEN WS-T (TX) = "Q" DISPLAY "FOUND"
           END-SEARCH.
           DISPLAY "AFTER-SEARCH".
           STOP RUN.
