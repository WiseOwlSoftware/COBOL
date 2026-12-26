      *>--- conformance-case
      *> id: 2002-AR-15_39_2-1
      *> rules: [2002-AR-15.39.2-1, 2002-RV-15.39.3-2, AR-15.50.3-1,
      *>    2014-AR-15.46.2-1, 2002-RV-15.39.3-3, 2014-RV-15.46.3-3,
      *>    RV-15.50.4-3, RV-15.50.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.39.2 1): "Argument-1 shall be an alphanumeric,
      *> national, or boolean literal; a data item of any class or
      *> category; a based entry; or a type-name." Each kind is
      *> given; the length is in alphanumeric character positions, in
      *> boolean positions for a boolean, and §2002:15.39.3 2): for
      *> "a national group item, an elementary data item of usage
      *> national other than a boolean data item, a national literal,
      *> or a type declaration for a data item of usage national" it
      *> is "equal to the length of argument-1 in national character
      *> positions." The numeric item of usage national has 4 of
      *> them. An index item's length is the implementor's, more than
      *> zero. The group GM is alphanumeric, so §2002:15.39.3 3) gives
      *> its length in alphanumeric positions: the national item in it
      *> counts with the positions that it occupies, not with its two
      *> characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LENARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-1 PIC X(7) VALUE SPACES.
       01 E-1 PIC ZZ,ZZ9.
       01 N-1 PIC N(6) VALUE N"NATION".
       01 N-2 PIC 9(4) USAGE NATIONAL VALUE 12.
       01 N-G GROUP-USAGE NATIONAL.
          05 N-G1 PIC N(2) VALUE N"AB".
          05 N-G2 PIC N(3) VALUE N"CDE".
       01 B-1 PIC 1(9) VALUE B"101010101".
       01 X-1 USAGE INDEX.
       01 BE PIC X(12) BASED.
       01 TA TYPEDEF.
          05 TA-1 PIC X(3).
          05 TA-2 PIC X(5).
       01 TN TYPEDEF PIC N(8).
       01 GM.
          05 GM-1 PIC X(3).
          05 GM-2 PIC N(2).
       01 C1 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION LENGTH ("ABCDE") = 5
               DISPLAY "ALPHANUMERIC LITERAL OK"
           ELSE
               DISPLAY "ALPHANUMERIC LITERAL WRONG"
           END-IF
           IF FUNCTION LENGTH (N"ABCD") = 4
               DISPLAY "NATIONAL LITERAL OK"
           ELSE
               DISPLAY "NATIONAL LITERAL WRONG"
           END-IF
           IF FUNCTION LENGTH (B"110") = 3
               DISPLAY "BOOLEAN LITERAL OK"
           ELSE
               DISPLAY "BOOLEAN LITERAL WRONG"
           END-IF
           IF FUNCTION LENGTH (A-1) = 7
               DISPLAY "ALPHANUMERIC ITEM OK"
           ELSE
               DISPLAY "ALPHANUMERIC ITEM WRONG"
           END-IF
           IF FUNCTION LENGTH (E-1) = 6
               DISPLAY "EDITED ITEM OK"
           ELSE
               DISPLAY "EDITED ITEM WRONG"
           END-IF
           IF FUNCTION LENGTH (N-1) = 6
               DISPLAY "NATIONAL ITEM OK"
           ELSE
               DISPLAY "NATIONAL ITEM WRONG"
           END-IF
           IF FUNCTION LENGTH (N-2) = 4
               DISPLAY "NATIONAL NUMERIC OK"
           ELSE
               DISPLAY "NATIONAL NUMERIC WRONG"
           END-IF
           IF FUNCTION LENGTH (N-G) = 5
               DISPLAY "NATIONAL GROUP OK"
           ELSE
               DISPLAY "NATIONAL GROUP WRONG"
           END-IF
           IF FUNCTION LENGTH (B-1) = 9
               DISPLAY "BOOLEAN ITEM OK"
           ELSE
               DISPLAY "BOOLEAN ITEM WRONG"
           END-IF
           IF FUNCTION LENGTH (BE) = 12
               DISPLAY "BASED ENTRY OK"
           ELSE
               DISPLAY "BASED ENTRY WRONG"
           END-IF
           IF FUNCTION LENGTH (TA) = 8
               DISPLAY "TYPE-NAME OK"
           ELSE
               DISPLAY "TYPE-NAME WRONG"
           END-IF
           IF FUNCTION LENGTH (TN) = 8
               DISPLAY "NATIONAL TYPE-NAME OK"
           ELSE
               DISPLAY "NATIONAL TYPE-NAME WRONG"
           END-IF
           IF FUNCTION LENGTH (X-1) > 0
               DISPLAY "INDEX ITEM OK"
           ELSE
               DISPLAY "INDEX ITEM WRONG"
           END-IF
           IF FUNCTION LENGTH (GM) * FUNCTION BYTE-LENGTH (C1)
                 = FUNCTION BYTE-LENGTH (GM)
               DISPLAY "MIXED GROUP OK"
           ELSE
               DISPLAY "MIXED GROUP WRONG"
           END-IF
           STOP RUN.
