      *>--- conformance-case
      *> id: 2002-GR-8_2-p7
      *> rules: [2002-GR-8.2-p7]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.2 p7 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: 8.10
      *> lists the context-sensitive words LC_ALL and LC_TIME
      *> (underscore) for the SET statement; LC-ALL and LC-TIME are not
      *> those keywords, so the SET statements are not valid 2002
      *> syntax; by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SETSYSDF.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-A     PIC X(40).
000600 01  WS-B     PIC X(40).
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900     SET LOCALE LC_ALL TO SYSTEM-DEFAULT
001000     MOVE FUNCTION LOCALE-DATE("20020315") TO WS-A
001100     SET LOCALE LC_TIME TO USER-DEFAULT
001200     SET LOCALE LC_TIME TO SYSTEM-DEFAULT
001300     MOVE FUNCTION LOCALE-DATE("20020315") TO WS-B
001400     IF WS-A = WS-B
001500         DISPLAY "SAME"
001600     ELSE
001700         DISPLAY "DIFFERENT"
001800     END-IF
001900     STOP RUN.
