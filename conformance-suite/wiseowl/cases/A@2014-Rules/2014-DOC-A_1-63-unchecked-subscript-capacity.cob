      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript-capacity
      *> rules: [2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-BOUND-SUBSCRIPT, a dynamic-capacity table. An
      *>   occurrence outside 1 through the capacity, 0 and a
      *>   negative number too, reads the value a new occurrence has:
      *>   its VALUE or INITIALIZED value, else spaces or zero. No
      *>   read changes the capacity.
      *> A store at 0 or below is lost. A store past the capacity
      *>   makes the table larger.
      *> In an occurrence out of range of an outer table the inner
      *>   one has no occurrence, and reads the same value (kb/Work
      *>   PB8256).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63SC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC S99.
       01 G.
          05 E PIC X(2) OCCURS DYNAMIC CAPACITY IN C1 FROM 2
             VALUE "vv".
       01 H.
          05 N PIC 9(2) OCCURS DYNAMIC CAPACITY IN C2 FROM 2.
       01 J.
          05 Q PIC X(2) OCCURS DYNAMIC CAPACITY IN C3 FROM 2
             INITIALIZED VALUE "qq".
       01 L.
          05 M OCCURS 2.
             10 W PIC X(2) OCCURS DYNAMIC CAPACITY IN C4 FROM 2
                VALUE "ww".
       01 K PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ab" TO E (1) E (2) Q (1) Q (2).
           MOVE 12 TO N (1) N (2).
           PERFORM SHOW VARYING I FROM -1 BY 1 UNTIL I > 4.
           PERFORM STORE VARYING I FROM -1 BY 1 UNTIL I > 0.
           MOVE C1 TO K.
           DISPLAY "LOST " K " " G " " H " " J.
           MOVE 4 TO I.
           PERFORM STORE.
           MOVE C1 TO K.
           DISPLAY "LARGER " K " " G " " H " " J.
           MOVE 5 TO I.
           DISPLAY "OUTER [" W (I, 1) "] [" M (I) "]".
           MOVE "zz" TO W (I, 1).
           MOVE M (1) TO M (I).
           DISPLAY "THEN [" L "]".
           STOP RUN.
       SHOW.
           DISPLAY I " [" E (I) "] [" N (I) "] [" Q (I) "]".
       STORE.
           MOVE "zz" TO E (I) Q (I).
           MOVE 7 TO N (I).
