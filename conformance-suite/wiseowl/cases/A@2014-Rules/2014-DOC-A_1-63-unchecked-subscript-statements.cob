      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript-statements
      *> rules: [2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 GR5 leaves the outcome of a fatal
      *> condition whose checking is off to the implementor;
      *> D-FATAL-UNCHECKED (docs/conformance section 3) states it.
      *> EC-BOUND-SUBSCRIPT, statements that use a table or an item
      *>   inside an occurrence out of range, in a record on its own
      *>   and in one a REDEFINES clause redefines (kb/Work PB8251).
      *> SORT and UNSTRING change nothing, SEARCH meets a key that
      *>   is 0, an index-name out of range is as another subscript,
      *>   INSPECT finds no character, STRING adds none and, into the
      *>   item, meets its overflow condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A63STMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC S9(4).
       01 CNT PIC 9(3).
       01 W PIC X(6).
       01 CR PIC X(2) VALUE "RR".
       01 ALONE.
          05 BEF PIC X(3) VALUE "xyz".
          05 A OCCURS 3 INDEXED BY NA.
             10 S OCCURS 2 ASCENDING KEY K INDEXED BY NS.
                15 K PIC 9(2).
                15 V PIC X(2).
             10 U PIC X(2).
          05 AFT PIC X(3) VALUE "uvw".
       01 AGAIN.
          05 BEF PIC X(3) VALUE "xyz".
          05 A OCCURS 3 INDEXED BY MA.
             10 S OCCURS 2 ASCENDING KEY K INDEXED BY MS.
                15 K PIC 9(2).
                15 V PIC X(2).
             10 U PIC X(2).
          05 AFT PIC X(3) VALUE "uvw".
       01 AGAIN-R REDEFINES AGAIN PIC X(36).
       01 KEPT PIC X(36) VALUE
          "xyz11a122b2u111a122b2u211a122b2u3uvw".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE KEPT TO ALONE AGAIN.
           PERFORM SHOW VARYING I FROM -1 BY 1 UNTIL I > 5.
           STOP RUN.
       SHOW.
           IF I > 0 AND I < 4 EXIT PARAGRAPH END-IF.
           DISPLAY I.
           MOVE 0 TO CNT. MOVE "......" TO W.
           SORT S OF ALONE (I) DESCENDING KEY K OF ALONE.
           SET NS TO 1.
           SEARCH S OF ALONE AT END DISPLAY "ALONE END"
              WHEN V OF ALONE (I NS) = "b2" DISPLAY "ALONE FOUND"
              WHEN K OF ALONE (I NS) = 0 DISPLAY "ALONE ZERO"
           END-SEARCH.
           SET NA TO 1. SET NA UP BY I. SET NA DOWN BY 1.
           MOVE "@" TO U OF ALONE (NA).
           INSPECT U OF ALONE (I) TALLYING CNT FOR ALL SPACES
              REPLACING ALL SPACE BY "?".
           STRING "A" U OF ALONE (I) "B" DELIMITED BY SIZE INTO W.
           STRING "Q" DELIMITED BY SIZE INTO U OF ALONE (I)
              ON OVERFLOW DISPLAY "ALONE OVERFLOW" END-STRING.
           UNSTRING CR INTO U OF ALONE (I).
           DISPLAY "ALONE " CNT " " W " "
              FUNCTION MAX (K OF ALONE (I 1) K OF ALONE (I 2)) " ["
              FUNCTION TRIM (U OF ALONE (I)) "]".
           IF ALONE NOT = KEPT DISPLAY "CHANGED" MOVE KEPT TO ALONE
           END-IF.
           MOVE 0 TO CNT. MOVE "......" TO W.
           SORT S OF AGAIN (I) DESCENDING KEY K OF AGAIN.
           SET MS TO 1.
           SEARCH S OF AGAIN AT END DISPLAY "AGAIN END"
              WHEN V OF AGAIN (I MS) = "b2" DISPLAY "AGAIN FOUND"
              WHEN K OF AGAIN (I MS) = 0 DISPLAY "AGAIN ZERO"
           END-SEARCH.
           SET MA TO 1. SET MA UP BY I. SET MA DOWN BY 1.
           MOVE "@" TO U OF AGAIN (MA).
           INSPECT U OF AGAIN (I) TALLYING CNT FOR ALL SPACES
              REPLACING ALL SPACE BY "?".
           STRING "A" U OF AGAIN (I) "B" DELIMITED BY SIZE INTO W.
           STRING "Q" DELIMITED BY SIZE INTO U OF AGAIN (I)
              ON OVERFLOW DISPLAY "AGAIN OVERFLOW" END-STRING.
           UNSTRING CR INTO U OF AGAIN (I).
           DISPLAY "AGAIN " CNT " " W " "
              FUNCTION MAX (K OF AGAIN (I 1) K OF AGAIN (I 2)) " ["
              FUNCTION TRIM (U OF AGAIN (I)) "]".
           IF AGAIN NOT = KEPT DISPLAY "CHANGED" MOVE KEPT TO AGAIN
           END-IF.
