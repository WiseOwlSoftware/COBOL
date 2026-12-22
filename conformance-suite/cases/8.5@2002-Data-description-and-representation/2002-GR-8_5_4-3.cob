      *>--- conformance-case
      *> id: 2002-GR-8_5_4-3
      *> rules: [2002-GR-8.5.4-3, 2014-GR-8.5.4-p1, 2014-GR-8.5.4-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.4 GR3 (Data description and representation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Portability: the program DISPLAYs L, an unedited
      *> numeric PIC 9 item; it must go through a numeric-edited item.
      *> The zero-length argument rule (8.5.4 GR1, GR3) is otherwise
      *> witnessed; by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> G is passed BY CONTENT: §2002:14.7.1.1 "For an argument or
      *> formal parameter that is described as a variable-occurrence
      *> data item passed by reference, the maximum length is used. For
      *> a variable-occurrence data item passed by content, the length
      *> of the argument is determined by the rules of the OCCURS
      *> clause for a sending data item", so only the content form
      *> passes the zero-length group of §2002:8.5.4 item 1 (kb/Work
      *> PB7264, PB5621).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 G.
          05 C PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
           MOVE 0 TO N
           CALL "SUBP" USING BY CONTENT G
           MOVE 3 TO N
           MOVE "ABC" TO G
           CALL "SUBP" USING BY CONTENT G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 9.
       01 E PIC -9.
       LINKAGE SECTION.
       01 P PIC X ANY LENGTH.
       PROCEDURE DIVISION USING P.
           MOVE FUNCTION LENGTH(P) TO L
           MOVE L TO E
           DISPLAY "LEN=" E
           IF L = 0
              DISPLAY "ZERO-LENGTH"
           ELSE
              DISPLAY "NONZERO"
           END-IF
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
