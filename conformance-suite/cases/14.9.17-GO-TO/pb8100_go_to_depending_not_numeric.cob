      *>--- conformance-case
      *> id: pb8100_go_to_depending_not_numeric
      *> rules: [GR-14.9.17.4-2, 2002-GR-14.8.16.3-2,
      *>     2014-GR-14.9.16.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8100. §2023:14.9.17.4 GR2 (§2002:14.8.16.3 GR2 and
      *> §2014:14.9.16.3 GR2 the same): "If the content of
      *> identifier-1 is not numeric, the EC-DATA-INCOMPATIBLE
      *> exception condition is set to exist. ... If checking for
      *> EC-DATA-INCOMPATIBLE is not enabled or the value of
      *> identifier-1 is anything other than the positive or unsigned
      *> integers 1, 2, ... , n, then no transfer occurs and control
      *> passes to the next statement in the normal sequence for
      *> execution." No TURN directive enables the checking here, so
      *> each selector that is not numeric (§2023:8.8.4.4.4 GR3 n)
      *> falls through, although its digits could be read as 1:
      *> a space beside the digit, a letter, a hyphen in an unsigned
      *> item, a character that is no sign in a sign position, a
      *> group MOVE's space, and a table element. The packed item's
      *> bytes 00 10 hold digits 0, 0, 1 and a sign position of zero,
      *> which is no sign. Each line is missing, and P1 stands in its
      *> place, when the statement transfers.
      *> The last two statements hold numeric content, +2 and 02, and
      *> transfer to the second procedure-name (P2, then P3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8100A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> Each group holds the characters a selector is read from.
       01 GT PIC X(2) VALUE "1 ".
       01 NT REDEFINES GT PIC 9(2).
       01 GL PIC X(2) VALUE " 1".
       01 NL REDEFINES GL PIC 9(2).
       01 GM PIC X(2) VALUE "1A".
       01 NM REDEFINES GM PIC 9(2).
       01 GS PIC X(2) VALUE "-1".
       01 NS REDEFINES GS PIC 9(2).
       01 GP PIC X(2) VALUE "1*".
       01 NP REDEFINES GP PIC S9 SIGN IS TRAILING SEPARATE CHARACTER.
       01 GOOD-X PIC X(2) VALUE "2+".
       01 GOOD-N REDEFINES GOOD-X PIC S9
           SIGN IS TRAILING SEPARATE CHARACTER.
       01 GI.
          05 PART-X PIC X(2) VALUE "1 ".
       01 NI.
          05 ITEM-N PIC 9(2).
       01 GD PIC X(2) VALUE X"0010".
       01 ND REDEFINES GD PIC S9(3) USAGE PACKED-DECIMAL.
       01 GR.
          05 PIC X(2) VALUE "01".
          05 PIC X(2) VALUE "1 ".
          05 PIC X(2) VALUE "02".
       01 TR REDEFINES GR.
          05 TN PIC 9(2) OCCURS 3 TIMES.
       01 IX PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       T1.
           GO TO P1 P2 DEPENDING ON NT.
           DISPLAY "TRAILING SPACE".
           GO TO P1 P2 DEPENDING ON NL.
           DISPLAY "LEADING SPACE".
           GO TO P1 P2 DEPENDING ON NM.
           DISPLAY "LETTER".
           GO TO P1 P2 DEPENDING ON NS.
           DISPLAY "HYPHEN".
           GO TO P1 P2 DEPENDING ON NP.
           DISPLAY "NOT A SIGN".
           MOVE GI TO NI.
           GO TO P1 P2 DEPENDING ON ITEM-N.
           DISPLAY "GROUP MOVE".
           MOVE 2 TO IX.
           GO TO P1 P2 DEPENDING ON TN (IX).
           DISPLAY "SUBSCRIPTED".
           GO TO P1 P2 DEPENDING ON ND.
           DISPLAY "PACKED".
           GO TO BAD P2 DEPENDING ON GOOD-N.
           DISPLAY "NO TRANSFER TO P2".
           STOP RUN.
       BAD.
           DISPLAY "BAD".
           STOP RUN.
       P1.
           DISPLAY "P1".
           STOP RUN.
       P2.
           DISPLAY "P2".
           MOVE 3 TO IX.
           GO TO BAD P3 DEPENDING ON TN (IX).
           DISPLAY "NO TRANSFER TO P3".
           STOP RUN.
       P3.
           DISPLAY "P3".
           STOP RUN.
