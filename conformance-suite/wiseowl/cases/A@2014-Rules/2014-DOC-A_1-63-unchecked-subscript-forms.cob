      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript-forms
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 GR5 leaves the outcome of a fatal
      *> condition whose checking is off to the implementor;
      *> D-FATAL-UNCHECKED (docs/conformance section 3) states it.
      *> EC-BOUND-SUBSCRIPT, the two ways the compiler holds a
      *>   record: ALONE as typed items, AGAIN, which a REDEFINES
      *>   clause redefines, as its characters. The outcome is the
      *>   same for an item of each class (kb/Work PB8251): no
      *>   character, a number 0, a bit item zeros; MOVE of an empty
      *>   item gives spaces; a store, an ADD, an INITIALIZE and a
      *>   group move into the occurrence are lost, and no item of
      *>   the record changes.
      *> One subscript out of range is enough: with 1 and 4, 2 and
      *>   -1, 0 and 4 or 3 and -2 the place the two would add up to
      *>   is inside the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A63FORMS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC S9(4).
       01 J PIC S9(4).
       01 S PIC 9.
       01 ALONE.
          05 BEF PIC X(3) VALUE "xyz".
          05 A OCCURS 2.
             10 E OCCURS 3.
                15 X PIC X(3).
                15 D PIC S9(3).
                15 Z PIC ZZ9.
                15 C PIC S9(4) COMP.
                15 P PIC S9(3) COMP-3.
                15 L USAGE BINARY-LONG.
                15 F USAGE FLOAT-LONG.
                15 N PIC N(2).
                15 B PIC 1(8) USAGE BIT.
                15 G.
                   20 H PIC X(2) OCCURS 2.
          05 AFT PIC X(3) VALUE "uvw".
       01 AGAIN.
          05 BEF PIC X(3) VALUE "xyz".
          05 A OCCURS 2.
             10 E OCCURS 3.
                15 X PIC X(3).
                15 D PIC S9(3).
                15 Z PIC ZZ9.
                15 C PIC S9(4) COMP.
                15 P PIC S9(3) COMP-3.
                15 L USAGE BINARY-LONG.
                15 F USAGE FLOAT-LONG.
                15 N PIC N(2).
                15 B PIC 1(8) USAGE BIT.
                15 G.
                   20 H PIC X(2) OCCURS 2.
          05 AFT PIC X(3) VALUE "uvw".
       01 AGAIN-R REDEFINES AGAIN PIC X(4).
       01 KEPT PIC X(234).
       01 TW.
          05 TX PIC X(3).
          05 TD PIC X(3).
          05 TZ PIC X(3).
          05 TN PIC N(2).
          05 TB PIC 1(8).
          05 TG PIC X(4).
       01 TV PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
              PERFORM VARYING J FROM 1 BY 1 UNTIL J > 3
                 MOVE "abc" TO X OF ALONE (I J)
                 MOVE 12 TO D OF ALONE (I J) Z OF ALONE (I J)
                    C OF ALONE (I J) P OF ALONE (I J)
                    L OF ALONE (I J) F OF ALONE (I J)
                 MOVE N"mn" TO N OF ALONE (I J)
                 MOVE B"01000001" TO B OF ALONE (I J)
                 MOVE "ghij" TO G OF ALONE (I J)
              END-PERFORM
           END-PERFORM.
           MOVE ALONE TO AGAIN KEPT.
           PERFORM VARYING S FROM 1 BY 1 UNTIL S > 7
              EVALUATE S
                 WHEN 1 MOVE 0 TO I MOVE 1 TO J
                 WHEN 2 MOVE 1 TO I MOVE 0 TO J
                 WHEN 3 MOVE 1 TO I MOVE 4 TO J
                 WHEN 4 MOVE 2 TO I MOVE -1 TO J
                 WHEN 5 MOVE 3 TO I MOVE 3 TO J
                 WHEN 6 MOVE 0 TO I MOVE 4 TO J
                 WHEN 7 MOVE 3 TO I MOVE -2 TO J
              END-EVALUATE
              DISPLAY I " " J
              PERFORM SHOW
           END-PERFORM.
           STOP RUN.
       SHOW.
           DISPLAY "ALONE [" X OF ALONE (I J) "][" D OF ALONE (I J) "]["
              Z OF ALONE (I J) "][" C OF ALONE (I J) "][" P OF ALONE (I
                 J) "]["
              N OF ALONE (I J) "][" B OF ALONE (I J) "][" G OF ALONE (I
                 J) "]["
              H OF ALONE (I J 1) "]".
           MOVE ALL "*" TO TW.
           MOVE X OF ALONE (I J) TO TX. MOVE D OF ALONE (I J) TO TD.
           MOVE Z OF ALONE (I J) TO TZ. MOVE N OF ALONE (I J) TO TN.
           MOVE B OF ALONE (I J) TO TB. MOVE G OF ALONE (I J) TO TG.
           COMPUTE TV = D OF ALONE (I J) + C OF ALONE (I J) + P OF
                 ALONE (I J)
              + L OF ALONE (I J) + F OF ALONE (I J) + 1.
           DISPLAY "   [" TX "][" TD "][" TZ "][" TN "][" TB "]["
              TG "] " TV.
           IF X OF ALONE (I J) = SPACES AND D OF ALONE (I J) = 0 AND C
                 OF ALONE (I J) = 0
              AND P OF ALONE (I J) = 0 AND L OF ALONE (I J) = 0 AND F
                 OF ALONE (I J) = 0
              AND N OF ALONE (I J) = SPACES AND B OF ALONE (I J) =
                 B"00000000"
              AND G OF ALONE (I J) = SPACES DISPLAY "   EMPTY" END-IF.
           MOVE "###" TO X OF ALONE (I J). MOVE 7 TO D OF ALONE (I J) Z
                 OF ALONE (I J)
              C OF ALONE (I J) P OF ALONE (I J) L OF ALONE (I J) F OF
                 ALONE (I J).
           MOVE N"##" TO N OF ALONE (I J). MOVE B"11111111" TO B OF
                 ALONE (I J).
           MOVE "####" TO G OF ALONE (I J). MOVE "##" TO H OF ALONE (I
                 J 2).
           ADD 1 TO D OF ALONE (I J) C OF ALONE (I J) P OF ALONE (I J)
                 L OF ALONE (I J) F OF ALONE (I J).
           INITIALIZE E OF ALONE (I J). MOVE E OF ALONE (1 1) TO E OF
                 ALONE (I J).
           IF ALONE NOT = KEPT DISPLAY "   CHANGED" MOVE KEPT TO ALONE
           END-IF.
           DISPLAY "AGAIN [" X OF AGAIN (I J) "][" D OF AGAIN (I J) "]["
              Z OF AGAIN (I J) "][" C OF AGAIN (I J) "][" P OF AGAIN (I
                 J) "]["
              N OF AGAIN (I J) "][" B OF AGAIN (I J) "][" G OF AGAIN (I
                 J) "]["
              H OF AGAIN (I J 1) "]".
           MOVE ALL "*" TO TW.
           MOVE X OF AGAIN (I J) TO TX. MOVE D OF AGAIN (I J) TO TD.
           MOVE Z OF AGAIN (I J) TO TZ. MOVE N OF AGAIN (I J) TO TN.
           MOVE B OF AGAIN (I J) TO TB. MOVE G OF AGAIN (I J) TO TG.
           COMPUTE TV = D OF AGAIN (I J) + C OF AGAIN (I J) + P OF
                 AGAIN (I J)
              + L OF AGAIN (I J) + F OF AGAIN (I J) + 1.
           DISPLAY "   [" TX "][" TD "][" TZ "][" TN "][" TB "]["
              TG "] " TV.
           IF X OF AGAIN (I J) = SPACES AND D OF AGAIN (I J) = 0 AND C
                 OF AGAIN (I J) = 0
              AND P OF AGAIN (I J) = 0 AND L OF AGAIN (I J) = 0 AND F
                 OF AGAIN (I J) = 0
              AND N OF AGAIN (I J) = SPACES AND B OF AGAIN (I J) =
                 B"00000000"
              AND G OF AGAIN (I J) = SPACES DISPLAY "   EMPTY" END-IF.
           MOVE "###" TO X OF AGAIN (I J). MOVE 7 TO D OF AGAIN (I J) Z
                 OF AGAIN (I J)
              C OF AGAIN (I J) P OF AGAIN (I J) L OF AGAIN (I J) F OF
                 AGAIN (I J).
           MOVE N"##" TO N OF AGAIN (I J). MOVE B"11111111" TO B OF
                 AGAIN (I J).
           MOVE "####" TO G OF AGAIN (I J). MOVE "##" TO H OF AGAIN (I
                 J 2).
           ADD 1 TO D OF AGAIN (I J) C OF AGAIN (I J) P OF AGAIN (I J)
                 L OF AGAIN (I J) F OF AGAIN (I J).
           INITIALIZE E OF AGAIN (I J). MOVE E OF AGAIN (1 1) TO E OF
                 AGAIN (I J).
           IF AGAIN NOT = KEPT DISPLAY "   CHANGED" MOVE KEPT TO AGAIN
           END-IF.
