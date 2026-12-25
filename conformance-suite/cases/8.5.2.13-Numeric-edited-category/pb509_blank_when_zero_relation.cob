      *>--- conformance-case
      *> id: pb509_blank_when_zero_relation
      *> rules: [GR-8.5.2.13-2, GR-13.18.8.4-3, 2014-GR-8.5.2.11-2,
      *>    GR-8.5.2.13-p2, GR-8.5.2.12-1, 2014-GR-8.5.2.10-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB509, PB7480 - a BLANK WHEN ZERO item is numeric-edited (8.5.2.13), and it compares by
      *> its characters, blanked or not: "All comparisons involving numeric-edited data items are
      *> alphanumeric or national comparisons" (8.8.4.2.1, NOTE). Opposite a numeric integer data item,
      *> 8.8.4.2.5 moves the integer to characters and 8.8.4.2.7 compares them. ISO/IEC 1989:2023
      *> 13.18.8.4 GR3 ("If the subject of the entry is a sending data item, the object of an operation
      *> is a numeric or numeric-edited data item, and the content of the sending data item is all
      *> spaces, the value of the sending data item is considered to be zero") reaches the de-editing
      *> MOVE: the object is the receiving item, as in 12.3.7.4 GR13's "a sending item that has a
      *> numeric or numeric-edited receiving item". A relation's object is no receiver.
      *>   NE-NUMITEM   blanked BWZ vs a numeric item holding zero: "     " vs "00000" -> NE.
      *>   NE-EDITED    blanked BWZ vs a numeric-edited item holding "   00" -> NE.
      *>   EQ-BOTH-BWZ  two blanked BWZ items: "     " vs "     " -> EQ.
      *>   NE-NEG       blanked BWZ vs PIC S9(5) VALUE -3: "     " vs "00003" -> NE.
      *>   NE-FIVE      blanked BWZ vs a numeric item holding 5 -> NE.
      *>   NE-DIGITS    "   12" vs "00012" -> NE.
      *>   EQ-DIGITS    "00012" vs "00012" -> EQ.
      *>   NE-LITERAL   blanked BWZ vs the literal 0: "     " vs "0" space-extended -> NE.
      *>   NE-REFMOD    "  " vs "00" -> NE.
      *>   MOVE-ZERO    GR3: MOVE of the blanked item to a numeric item stores zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB509REL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PLAIN   PIC 9(5)  BLANK WHEN ZERO.
       01 WS-EDIT    PIC ZZZ99 BLANK WHEN ZERO.
       01 WS-OTHER   PIC 9(5)  BLANK WHEN ZERO.
       01 WS-ED2     PIC ZZZ99.
       01 WS-ZERONUM PIC 9(5)  VALUE 0.
       01 WS-FIVE    PIC 9(5)  VALUE 5.
       01 WS-NEG3    PIC S9(5) VALUE -3.
       01 WS-TWELVE  PIC 9(5)  VALUE 12.
       01 WS-NUM     PIC 9(5)  VALUE 7.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE 0 TO WS-PLAIN
           MOVE 0 TO WS-EDIT
           MOVE 0 TO WS-OTHER
           MOVE 0 TO WS-ED2
           IF WS-PLAIN = WS-ZERONUM
               DISPLAY "NE-NUMITEM-FALSE"
           ELSE
               DISPLAY "NE-NUMITEM-TRUE"
           END-IF
           IF WS-EDIT = WS-ED2
               DISPLAY "NE-EDITED-FALSE"
           ELSE
               DISPLAY "NE-EDITED-TRUE"
           END-IF
           IF WS-PLAIN = WS-OTHER
               DISPLAY "EQ-BOTH-BWZ-TRUE"
           ELSE
               DISPLAY "EQ-BOTH-BWZ-FALSE"
           END-IF
           IF WS-PLAIN = WS-NEG3
               DISPLAY "NE-NEG-FALSE"
           ELSE
               DISPLAY "NE-NEG-TRUE"
           END-IF
           IF WS-PLAIN = WS-FIVE
               DISPLAY "NE-FIVE-FALSE"
           ELSE
               DISPLAY "NE-FIVE-TRUE"
           END-IF
           MOVE 12 TO WS-EDIT
           IF WS-EDIT = WS-TWELVE
               DISPLAY "NE-DIGITS-FALSE"
           ELSE
               DISPLAY "NE-DIGITS-TRUE"
           END-IF
           MOVE 12 TO WS-PLAIN
           IF WS-PLAIN = WS-TWELVE
               DISPLAY "EQ-DIGITS-TRUE"
           ELSE
               DISPLAY "EQ-DIGITS-FALSE"
           END-IF
           MOVE 0 TO WS-PLAIN
           IF WS-PLAIN = 0
               DISPLAY "NE-LITERAL-FALSE"
           ELSE
               DISPLAY "NE-LITERAL-TRUE"
           END-IF
           IF WS-PLAIN(1:2) = WS-ZERONUM(1:2)
               DISPLAY "NE-REFMOD-FALSE"
           ELSE
               DISPLAY "NE-REFMOD-TRUE"
           END-IF
           MOVE WS-PLAIN TO WS-NUM
           IF WS-NUM = 0
               DISPLAY "MOVE-ZERO-TRUE"
           ELSE
               DISPLAY "MOVE-ZERO-FALSE"
           END-IF
           STOP RUN.
