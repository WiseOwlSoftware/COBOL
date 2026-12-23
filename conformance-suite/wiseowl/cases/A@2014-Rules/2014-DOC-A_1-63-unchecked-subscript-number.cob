      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript-number
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: { from: 2002 }
      *> source-format: fixed
      *>---
      *> D-FATAL-UNCHECKED (docs/conformance section 3): in a record
      *> not held as its characters, an item of an occurrence out of
      *> range has no content, so a number is zero, and a store is
      *> lost. A group move to the record makes the compiler hold
      *> the numbers as their characters; execution goes on all the
      *> same (kb/Work PB8256).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A63NUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC S9 VALUE 4.
       01 R.
          05 E OCCURS 3.
             10 B PIC 9V99.
             10 S PIC S9V99.
             10 L PIC S9V99 SIGN LEADING SEPARATE.
             10 N PIC 9(3).
             10 D PIC ZZ9.
             10 X PIC XX.
       01 K PIC X(54).
       01 W PIC S9(3)V99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "1" TO R. MOVE R TO K.
           PERFORM 2 TIMES
              DISPLAY "[" B (I) "][" S (I) "][" L (I) "][" N (I) "]["
                 X (I) "]"
              IF B (I) = 0 AND S (I) = 0 AND L (I) = 0 AND N (I) = 0
                 DISPLAY "ZERO" END-IF
              COMPUTE W = B (I) + S (I) + L (I) + N (I) + 1.25
              DISPLAY W
              MOVE D (I) TO W
              DISPLAY W
              MOVE 1.5 TO B (I) S (I) L (I) N (I) D (I)
              ADD 1 TO B (I) S (I) L (I) N (I)
              IF R = K DISPLAY "TABLE KEPT"
              ELSE DISPLAY "TABLE CHANGED" END-IF
              MOVE 0 TO I
           END-PERFORM.
           STOP RUN.
