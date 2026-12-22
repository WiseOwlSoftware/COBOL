      *>--- conformance-case
      *> id: pb8100_go_to_depending_not_numeric_85
      *> rules: [1985-GR-VI.6.4.7-p1, 1985-GR-VI.6.15.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB8100. §1985:VI.6.15.4 GR3 names no content that is
      *> not numeric, and §1985:VI.6.4.7 leaves it open: "the result
      *> of such a reference is undefined". WiseOwl COBOL's
      *> determination (D-INCOMPATIBLE-FIXED) is the result the later
      *> editions state (§2002:14.8.16.3 GR2): no transfer, whatever
      *> digits the selector holds. The last two selectors are numeric
      *> and transfer to the second procedure-name (GR3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8100B.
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
