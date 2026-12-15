      *>--- conformance-case
      *> id: pb7029-occurs-depending-group-operations-85
      *> rules: [1985-GR-VI.5.8.4-3]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.4 GR3, "When a group data item, having subordinate to it an entry that specifies
      *> format 2 of the OCCURS clause, is referenced, the part of the table area used in the operation
      *> is determined as follows: a. If the data item referenced by data-name-1 is outside the group, only
      *> that part of the table area that is specified by the value of the data item referenced by
      *> data-name-1 at the start of the operation will be used. b. If the data item referenced by
      *> data-name-1 is included in the same group and the group data item is referenced as a sending
      *> item, only that part of the table area that is specified by the value of the data item
      *> referenced by data-name-1 at the start of the operation will be used in the operation. If the
      *> group is a receiving item, the maximum length of the group will be used."
      *> G-OUT is a group of a two-character head and 1 TO 9 one-character items counted by CNT, which
      *> lies outside the group; its items hold "123456789". G-IN is a group of the count N-IN and 1 TO 9
      *> items, the count inside the group.
      *> Expected, each derived from the sizes the rule fixes:
      *> - with CNT 3, G-OUT is 2 + 3 = 5 characters: MOVE to the twelve-character DEST gives
      *>   "H:123" and seven spaces ("[H:123       ]"); with CNT 5, "[H:12345     ]"; with CNT 3 the
      *>   group equals the literal "H:123" ("G-OUT = H:123"); INSPECT G-OUT TALLYING counts "7" 0 times
      *>   with CNT 3 and once with CNT 9 ("TALLY 0", "TALLY 1").
      *> - G-IN as a sending item with N-IN 3 is 1 + 3 = 4 characters, "3123": "[3123        ]".
      *> - G-IN as a receiving item takes the maximum length, 1 + 9 = 10 characters, whatever N-IN held at
      *>   the start: N-IN is 2 before MOVE "9ABCDEFGHI" TO G-IN, which stores all ten characters, the
      *>   count 9 and item 9 "I" ("ITEM9=I"); had only the start count 2 been used, item 9 would
      *>   still hold "9" from the table fill.
      *> The items beyond a count are set again after every count change, so no line reads contents
      *> the rule leaves undefined ("The contents of the data items whose occurrence numbers exceed the
      *> value of the data item referenced by data-name-1 are undefined").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODOGROUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  CNT PIC 9 VALUE 9.
       77  K PIC 99.
       77  T PIC 99.
       01  DIGITS PIC X(9) VALUE "123456789".
       01  DEST PIC X(12).
       01  ONE PIC X.
       01  G-OUT.
           05  G-HEAD PIC XX VALUE "H:".
           05  G-ITEM PIC X OCCURS 1 TO 9 TIMES DEPENDING ON CNT.
       01  G-IN.
           05  N-IN PIC 9 VALUE 3.
           05  I-ITEM PIC X OCCURS 1 TO 9 TIMES DEPENDING ON N-IN.
       PROCEDURE DIVISION.
       P1.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 9
               MOVE DIGITS (K:1) TO G-ITEM (K)
               MOVE DIGITS (K:1) TO I-ITEM (K)
           END-PERFORM.
           MOVE 3 TO CNT.
           MOVE SPACES TO DEST.
           MOVE G-OUT TO DEST.
           DISPLAY "[" DEST "]".
           IF G-OUT = "H:123" DISPLAY "G-OUT = H:123".
           MOVE 5 TO CNT.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 5
               MOVE DIGITS (K:1) TO G-ITEM (K)
           END-PERFORM.
           MOVE G-OUT TO DEST.
           DISPLAY "[" DEST "]".
           MOVE 3 TO CNT.
           MOVE ZERO TO T.
           INSPECT G-OUT TALLYING T FOR ALL "7".
           IF T = 0 DISPLAY "TALLY 0" ELSE DISPLAY "TALLY BAD".
           MOVE 9 TO CNT.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 9
               MOVE DIGITS (K:1) TO G-ITEM (K)
           END-PERFORM.
           MOVE ZERO TO T.
           INSPECT G-OUT TALLYING T FOR ALL "7".
           IF T = 1 DISPLAY "TALLY 1" ELSE DISPLAY "TALLY BAD".
           MOVE 3 TO N-IN.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 3
               MOVE DIGITS (K:1) TO I-ITEM (K)
           END-PERFORM.
           MOVE SPACES TO DEST.
           MOVE G-IN TO DEST.
           DISPLAY "[" DEST "]".
           MOVE 2 TO N-IN.
           MOVE "9ABCDEFGHI" TO G-IN.
           MOVE I-ITEM (9) TO ONE.
           DISPLAY "ITEM9=" ONE.
           STOP RUN.
