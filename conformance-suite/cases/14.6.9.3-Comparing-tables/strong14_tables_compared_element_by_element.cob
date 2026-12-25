      *>--- conformance-case
      *> id: strong14_tables_compared_element_by_element
      *> rules: [GR-14.6.9.3-p1, GR-14.6.9.3-p2,
      *>    2014-GR-8.5.1.6.3.5.2-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.6.9.3: "a dynamic-capacity table may be compared with
      *> another dynamic-capacity table, an occurs-depending table, or
      *> a fixed-capacity table"; "the first element of the first
      *> table, if any, is compared with the first element of the other
      *> table. If they are unequal, the comparison terminates." Each
      *> pair differs one way in its first element and the other way
      *> later: in the second element, in the number of elements. The
      *> relation follows the first element. A comparison by capacity,
      *> or one the last difference decides, prints the other word.
      *> At the end GA has three elements and GO-1 one, equal to the
      *> first of GA: "comparison continues by comparing each
      *> successive remaining element of the larger table with spaces".
      *> The second element of GA is spaces and the third zz, which is
      *> greater than spaces in STANDARD-1. A compiler that compares
      *> only the first remaining element prints THIRD IGNORED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14TBC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 2.
       01 GA.
          05 HA PIC X VALUE "h".
          05 TA PIC X(2) OCCURS DYNAMIC CAPACITY IN CA FROM 1 TO 6.
       01 GB.
          05 HB PIC X VALUE "h".
          05 TB PIC X(2) OCCURS DYNAMIC CAPACITY IN CB FROM 1 TO 6.
       01 GO-1.
          05 HO PIC X VALUE "h".
          05 TOD PIC X(2) OCCURS 1 TO 4 TIMES DEPENDING ON K.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ab" TO TA (1) TB (1) TOD (1)
           MOVE "yy" TO TA (2) TB (2) TOD (2)
           IF GA = GB DISPLAY "DYNAMIC EQUAL"
           ELSE DISPLAY "DYNAMIC UNEQUAL" END-IF
           IF GA = GO-1 DISPLAY "DEPENDING EQUAL"
           ELSE DISPLAY "DEPENDING UNEQUAL" END-IF
           MOVE "ac" TO TB (1) TOD (1)
           MOVE "aa" TO TB (2) TOD (2)
           IF GA < GB DISPLAY "DYNAMIC LESS"
           ELSE DISPLAY "DYNAMIC NOT LESS" END-IF
           IF GA < GO-1 DISPLAY "DEPENDING LESS"
           ELSE DISPLAY "DEPENDING NOT LESS" END-IF
           MOVE "zz" TO TA (3)
           IF GA < GB DISPLAY "LONGER BUT LESS"
           ELSE DISPLAY "LONGER AND NOT LESS" END-IF
           MOVE 1 TO K
           IF GO-1 > GA DISPLAY "SHORTER BUT GREATER"
           ELSE DISPLAY "SHORTER AND NOT GREATER" END-IF
           MOVE "ac" TO TA (1)
           MOVE SPACES TO TA (2)
           IF GA > GO-1 DISPLAY "THIRD DECIDES"
           ELSE DISPLAY "THIRD IGNORED" END-IF
           STOP RUN.
