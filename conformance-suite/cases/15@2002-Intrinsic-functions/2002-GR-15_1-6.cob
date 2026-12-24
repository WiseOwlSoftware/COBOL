      *>--- conformance-case
      *> id: 2002-GR-15_1-6
      *> rules: [2002-GR-15.1-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.1 GR6: "Index functions. These are of the class and
      *> category index." MAX and MIN of index data items return an
      *> index, which SET gives to an index-name. The implementor
      *> gives the value of an index for an occurrence number
      *> (§2002:13.16.58.3 GR9), so which of the two is the greater
      *> is not known here: the relation W1 > W2 tells it, and the
      *> function, which compares by the rules of simple conditions,
      *> must agree with it. Each function is called with its
      *> arguments in both orders, so one that returns its first or
      *> its last argument fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL VALUE "ABCDE".
          05 ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 W1 USAGE INDEX.
       01 W2 USAGE INDEX.
       01 HI-E PIC X.
       01 LO-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 2
           SET W1 TO IX
           SET IX TO 4
           SET W2 TO IX
           IF W1 > W2
               MOVE "B" TO HI-E
               MOVE "D" TO LO-E
           ELSE
               MOVE "D" TO HI-E
               MOVE "B" TO LO-E
           END-IF
           SET IX TO FUNCTION MAX (W1 W2)
           IF ELT (IX) = HI-E
               DISPLAY "MAX FIRST ORDER OK"
           ELSE
               DISPLAY "MAX FIRST ORDER WRONG"
           END-IF
           SET IX TO FUNCTION MAX (W2 W1)
           IF ELT (IX) = HI-E
               DISPLAY "MAX OTHER ORDER OK"
           ELSE
               DISPLAY "MAX OTHER ORDER WRONG"
           END-IF
           SET IX TO FUNCTION MIN (W1 W2)
           IF ELT (IX) = LO-E
               DISPLAY "MIN FIRST ORDER OK"
           ELSE
               DISPLAY "MIN FIRST ORDER WRONG"
           END-IF
           SET IX TO FUNCTION MIN (W2 W1)
           IF ELT (IX) = LO-E
               DISPLAY "MIN OTHER ORDER OK"
           ELSE
               DISPLAY "MIN OTHER ORDER WRONG"
           END-IF
           STOP RUN.
