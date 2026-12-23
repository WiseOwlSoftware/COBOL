      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript-redefined
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: { from: 2002 }
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 GR5 leaves the outcome of a fatal
      *> condition whose checking is off to the implementor;
      *> D-FATAL-UNCHECKED states it. An item inside an occurrence
      *> that a REDEFINES clause redefines is held as its characters.
      *> The subscript 4 of a table of 3 stands past their end: a
      *> store is lost, a character or national item reads as spaces,
      *> a USAGE BIT item as zeros, and PIC S9(4) COMP as the number
      *> of two spaces, 8224. The table does not change (kb/Work
      *> PB8256).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A63REDEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC S99 VALUE 4.
       01 R.
          05 E OCCURS 3.
             10 B PIC 1(8) USAGE BIT.
             10 B9 REDEFINES B PIC X.
             10 N PIC N(2).
             10 N9 REDEFINES N PIC X(4).
             10 G.
                15 T PIC X OCCURS 2.
                15 U PIC N.
             10 G9 REDEFINES G PIC X(4).
             10 C PIC XX.
             10 C9 REDEFINES C PIC S9(4) COMP.
             10 Z PIC X.
       01 K PIC X(36).
       01 W PIC X(12).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "Z" TO R.
           MOVE R TO K.
           PERFORM 2 TIMES
              DISPLAY "B  [" B (I) "]"
              DISPLAY "B9 [" B9 (I) "]"
              DISPLAY "N  [" N (I) "]"
              DISPLAY "N9 [" N9 (I) "]"
              DISPLAY "T  [" T (I 2) "]"
              DISPLAY "U  [" U (I) "]"
              DISPLAY "G  [" G (I) "]"
              DISPLAY "C9 [" C9 (I) "]"
              IF B (I) = B"00000000" DISPLAY "B IS ZEROS" END-IF
              IF N (I) = N"  " DISPLAY "N IS SPACES" END-IF
              MOVE B"11111111" TO B (I)
              MOVE N"PQ" TO N (I)
              MOVE N"V" TO U (I)
              MOVE "Y" TO T (I 1)
              MOVE 7 TO C9 (I)
              MOVE ALL "Q" TO E (I)
              MOVE E (I) TO W
              IF R = K DISPLAY "TABLE KEPT"
              ELSE DISPLAY "TABLE CHANGED" END-IF
              MOVE 0 TO I
           END-PERFORM.
           STOP RUN.
