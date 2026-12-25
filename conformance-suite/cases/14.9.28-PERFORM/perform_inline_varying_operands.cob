      *>--- conformance-case
      *> id: perform_inline_varying_operands
      *> rules: [2002-SR-14.8.27.2-3, 2014-SR-14.9.27.2-3,
      *>    SR-14.9.28.3-3, 2002-SR-14.8.27.2-5,
      *>    2014-SR-14.9.27.2-5, SR-14.9.28.3-4,
      *>    2002-SR-14.8.27.2-6, 2014-SR-14.9.27.2-6,
      *>    SR-14.9.28.3-5, 2002-SR-14.8.27.2-7,
      *>    2014-SR-14.9.27.2-7, SR-14.9.28.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of the perform-inline-varying, -after, -index,
      *> -from-index and -noninteger-from-index tests: the operands of
      *> an inline PERFORM as §2023:14.9.28.3 SR3 to SR6
      *> (§2014:14.9.27.2 and §2002:14.8.27.2 SR3, SR5 to SR7) allow
      *> them. Each line shows the values of the induction variables.
      *> LITERALS: I 1 and 2, and for each J from 1 by 2: 1 3. INDEX
      *> ITEM: IX from the integer item K, 2, by K: 2 4. INDEX LITERAL:
      *> IX from 1 by 3: 1 4. AFTER INDEX: I 1, and IX from 1 by K: 1
      *> 3. FROM INDEX: I from IX, which is 3, by K: 3 5, and by the
      *> literal 2: 3 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFINLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  E PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  I PIC 9 VALUE 1.
       01  J PIC 9 VALUE 1.
       01  K PIC 9 VALUE 1.
       01  F PIC 9V9 VALUE 1.
       01  I-E PIC X.
       01  J-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "LITERALS"
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
                   AFTER J FROM 1 BY 2 UNTIL J > 3
               PERFORM SHOW-I-J
           END-PERFORM
           MOVE 2 TO K
           DISPLAY "INDEX ITEM"
           PERFORM VARYING IX FROM K BY K UNTIL IX > 4
               SET I TO IX
               PERFORM SHOW-I
           END-PERFORM
           DISPLAY "INDEX LITERAL"
           PERFORM VARYING IX FROM 1 BY 3 UNTIL IX > 4
               SET I TO IX
               PERFORM SHOW-I
           END-PERFORM
           DISPLAY "AFTER INDEX"
           PERFORM VARYING I FROM 1 UNTIL I > 1
                   AFTER IX FROM 1 BY K UNTIL IX > 3
               SET J TO IX
               PERFORM SHOW-I-J
           END-PERFORM
           SET IX TO 3
           DISPLAY "FROM INDEX"
           PERFORM VARYING I FROM IX BY K UNTIL I > 5
               PERFORM SHOW-I
           END-PERFORM
           PERFORM VARYING I FROM IX BY 2 UNTIL I > 5
               PERFORM SHOW-I
           END-PERFORM
           STOP RUN.
       SHOW-I.
           MOVE I TO I-E
           DISPLAY I-E.
       SHOW-I-J.
           MOVE I TO I-E
           MOVE J TO J-E
           DISPLAY I-E J-E.
