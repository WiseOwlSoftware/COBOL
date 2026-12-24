      *>--- conformance-case
      *> id: pb8332_national_table_in_group_move
      *> rules: [GR-14.9.25.4-9, GR-14.6.9.2-p1, GR-14.6.9.2-2,
      *>    GR-14.6.9.2-p3, GR-14.6.9.3-p2, GR-8.8.4.2.17-p1,
      *>    2014-GR-14.6.9-2, 2014-GR-8.5.1.9-2]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the device form of a national item in DISPLAY is
      *> the implementor's (§2023:14.9.11.4 GR1).
      *>
      *> kb/Work PB8332: a table of national elements in a
      *> variable-length group, moved to and compared with a compatible
      *> group.
      *>
      *> ISO 14.9.25.4 GR9a: "Where two tables correspond, as specified
      *> in 8.5.1.12.2, Positional correspondence, the table in the
      *> sending group is moved to the corresponding table in the
      *> receiving group", and what is not in the tables goes "to the
      *> corresponding character position in the receiving group". An
      *> element of PIC N occupies two bytes; a move that counts it
      *> once takes all that follows from a wrong place.
      *>
      *> 14.6.9.2: a receiving table with more occurrences than the
      *> sender's has "all the remaining elements" "space filled" (2, 3
      *> and 7), and one below its minimum capacity gets further
      *> elements "filled with spaces" (4). The space of a national
      *> element is the national space, which N" " is equal to.
      *> 14.6.9.3 compares "each successive remaining element of the
      *> larger table with spaces": equal (3, 5 and 7), and unequal
      *> when the third element holds "z" (6).
      *>
      *> 8.8.4.2.17: a dynamic-length item in the groups takes part
      *> with its current length, and the shorter content is extended
      *> with spaces (8). 9 is the element of three national positions,
      *> 10 the READ INTO of a record with a fixed table, whose implied
      *> MOVE follows the same rule.
      *>
      *> 11 and 12 move to and from a national group, which is a group
      *> item: GR9 speaks of group items, and the exclusion of GR4 is
      *> for a move that "does not reference a variable-length group".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8332.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P8332F" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR.
          05 FP PIC X(3).
          05 FT PIC N USAGE NATIONAL OCCURS 3.
          05 FQ PIC X(3).
       WORKING-STORAGE SECTION.
       01 V.
          05 VP PIC X(3).
          05 VT PIC N USAGE NATIONAL OCCURS DYNAMIC
             CAPACITY IN VC FROM 1 TO 6.
          05 VQ PIC X(3).
       01 R.
          05 RP PIC X(3).
          05 RT PIC N USAGE NATIONAL OCCURS 3.
          05 RQ PIC X(3).
       01 M.
          05 MP PIC X(3).
          05 MT PIC N USAGE NATIONAL OCCURS DYNAMIC
             CAPACITY IN MC FROM 4 TO 6.
          05 MQ PIC X(3).
       01 D1.
          05 DA PIC X VALUE "A".
          05 DD PIC N DYNAMIC LENGTH LIMIT 9 USAGE NATIONAL.
          05 DT PIC N(3) USAGE NATIONAL OCCURS DYNAMIC
             CAPACITY IN DC FROM 1 TO 4.
          05 DZ PIC X VALUE "Z".
       01 D2.
          05 EA PIC X VALUE "A".
          05 EE PIC N DYNAMIC LENGTH LIMIT 9 USAGE NATIONAL.
          05 ET PIC N(3) USAGE NATIONAL OCCURS 2.
          05 EZ PIC X VALUE "Z".
       01 V2.
          05 WP PIC N(2) USAGE NATIONAL VALUE N"AB".
          05 WT PIC N USAGE NATIONAL OCCURS DYNAMIC
             CAPACITY IN WC FROM 1 TO 6.
          05 WQ PIC N(3) USAGE NATIONAL VALUE N"DEF".
       01 G GROUP-USAGE NATIONAL.
          05 GP PIC N(2).
          05 GT PIC N OCCURS 3.
          05 GQ PIC N(3).
       01 N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET VC TO 2. MOVE "ABC" TO VP. MOVE "DEF" TO VQ.
           MOVE N"n" TO VT (1). MOVE N"m" TO VT (2).
           MOVE V TO R.
           DISPLAY "1 " RP RT (1) RT (2) "[" RT (3) "]" RQ.
           IF RT (3) = N" " DISPLAY "2 SPACE" ELSE DISPLAY "2 ?".
           IF V = R DISPLAY "3 EQUAL" ELSE DISPLAY "3 ?".
           MOVE V TO M. MOVE MC TO N.
           DISPLAY "4 " MP MT (1) MT (2) "[" MT (3) MT (4) "]" MQ N.
           IF MT (3) = N" " AND MT (4) = N" " AND R = M
              DISPLAY "5 EQUAL" ELSE DISPLAY "5 ?".
           MOVE N"z" TO RT (3). MOVE "GHI" TO RQ. MOVE R TO V.
           MOVE VC TO N.
           DISPLAY "6 " VP VT (1) VT (2) VT (3) VQ N.
           MOVE "GHI" TO MQ.
           IF V = M DISPLAY "6 ?" ELSE DISPLAY "6 UNEQUAL".
           SET DC TO 1. MOVE N"opq" TO DT (1). MOVE N"dyn" TO DD.
           MOVE D1 TO D2.
           DISPLAY "7 " EA EE ET (1) "[" ET (2) "]" EZ.
           IF ET (2) = N"   " AND D1 = D2 DISPLAY "7 EQUAL".
           MOVE N"dyn  " TO EE.
           IF D1 = D2 DISPLAY "8 EQUAL" ELSE DISPLAY "8 ?".
           MOVE N"rst" TO ET (2). MOVE D2 TO D1. MOVE DC TO N.
           DISPLAY "9 " DA "[" DD "]" DT (1) DT (2) DZ N.
           SET VC TO 1.
           OPEN OUTPUT F. WRITE FR FROM V. CLOSE F.
           MOVE "???" TO VP VQ.
           OPEN INPUT F. READ F INTO V. CLOSE F. MOVE VC TO N.
           DISPLAY "10 " VP VT (1) "[" VT (2) VT (3) "]" VQ N.
           SET WC TO 2. MOVE N"n" TO WT (1). MOVE N"m" TO WT (2).
           MOVE V2 TO G.
           DISPLAY "11 " GP GT (1) GT (2) "[" GT (3) "]" GQ.
           IF V2 = G DISPLAY "11 EQUAL" ELSE DISPLAY "11 ?".
           MOVE N"z" TO GT (3). MOVE G TO V2. MOVE WC TO N.
           DISPLAY "12 " WP WT (1) WT (2) WT (3) WQ N.
           STOP RUN.
