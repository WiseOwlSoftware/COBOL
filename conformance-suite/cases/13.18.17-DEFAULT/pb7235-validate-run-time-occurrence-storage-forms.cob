      *>--- conformance-case
      *> id: pb7235-validate-run-time-occurrence-storage-forms
      *> rules: [GR-13.18.17.4-1, 2014-SR-14.9.46.2-1,
      *>    2002-SR-14.8.46.2-1, SR-14.9.50.3-1, 2002-GR-13.16.16.3-1,
      *>    2014-GR-13.18.17.3-1, 2002-GR-14.8.46.3-7,
      *>    2014-GR-14.9.46.3-7, GR-14.9.50.4-7]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.17.4 GR1: a reference to an element of the
      *> operand reads the default value established for it; one outside
      *> the operand reads the content (no default is established for it,
      *> §2023:14.9.50.4 GR6 a). Each table below holds QTY X(2) DEFAULT
      *> "DF" and T1 INVALID WHEN QTY (K) = "DF", all QTY spaces, and is
      *> validated one occurrence at a time with K chosen at run time,
      *> in each storage form a table takes: a REDEFINES of another item
      *> (R), an EXTERNAL record (X), a two-level table whose operand pins
      *> one level or both (T), and a LINKAGE record passed BY REFERENCE
      *> (L). Expected: a reference to an occurrence outside the operand
      *> raises nothing; one inside reads "DF" and raises RELATION.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7235SF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 GLOBAL.
       01 J PIC 9 GLOBAL.
       01 BASE PIC X(6).
       01 RTB REDEFINES BASE.
          05 RENT OCCURS 2.
             10 RQTY PIC X(2) DEFAULT "DF".
             10 RT1  PIC X INVALID WHEN RQTY (K) = "DF".
       01 XTB EXTERNAL.
          05 XENT OCCURS 2.
             10 XQTY PIC X(2) DEFAULT "DF".
             10 XT1  PIC X INVALID WHEN XQTY (K) = "DF".
       01 TWO.
          05 OUTER OCCURS 2.
             10 INNER OCCURS 2.
                15 TQTY PIC X(2) DEFAULT "DF".
                15 TT1  PIC X INVALID WHEN TQTY (K, J) = "DF".
       01 LREC.
          05 LENT OCCURS 2.
             10 LQTY PIC X(2) DEFAULT "DF".
             10 LT1  PIC X INVALID WHEN LQTY (K) = "DF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-R SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-RELATION.
       D-R1.
           DISPLAY "  RELATION".
       END DECLARATIVES.
       MAIN SECTION.
       M.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE "  A  A" TO BASE
           MOVE 1 TO K DISPLAY "R1 K1 RENT(2)" VALIDATE RENT (2)
           MOVE 2 TO K DISPLAY "R2 K2 RENT(2)" VALIDATE RENT (2)
           MOVE "  A  A" TO XTB
           MOVE 1 TO K DISPLAY "X1 K1 XENT(2)" VALIDATE XENT (2)
           MOVE 2 TO K DISPLAY "X2 K2 XENT(2)" VALIDATE XENT (2)
           MOVE "  A  A  A  A" TO TWO
           MOVE 1 TO K MOVE 2 TO J
           DISPLAY "T1 K1J2 OUTER(2)" VALIDATE OUTER (2)
           MOVE 2 TO K MOVE 2 TO J
           DISPLAY "T2 K2J2 OUTER(2)" VALIDATE OUTER (2)
           MOVE 2 TO K MOVE 1 TO J
           DISPLAY "T3 K2J1 INNER(2,2)" VALIDATE INNER (2, 2)
           MOVE 2 TO K MOVE 2 TO J
           DISPLAY "T4 K2J2 INNER(2,2)" VALIDATE INNER (2, 2)
           MOVE "  A  A" TO LREC
           CALL "SUBL" USING LREC
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK.
          05 KENT OCCURS 2.
             10 KQTY PIC X(2) DEFAULT "DF".
             10 KT1  PIC X INVALID WHEN KQTY (K) = "DF".
       PROCEDURE DIVISION USING LK.
       DECLARATIVES.
       D-R SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-RELATION.
       D-R1.
           DISPLAY "  RELATION".
       END DECLARATIVES.
       MAIN SECTION.
       M.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE 1 TO K DISPLAY "L1 K1 KENT(2)" VALIDATE KENT (2)
           MOVE 2 TO K DISPLAY "L2 K2 KENT(2)" VALIDATE KENT (2)
           GOBACK.
       END PROGRAM SUBL.
       END PROGRAM P7235SF.
