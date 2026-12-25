      *>--- conformance-case
      *> id: 1985-GR-III_2-p245
      *> rules: [1985-GR-III.2-p245, 1985-GR-III.2-p320, 1985-GR-III.2-p327,
      *>    1985-GR-III.2-p205]
      *> accept: [85]
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §1985:III.2 p245; §1985:III.2 p320; §1985:III.2 p327 ((section
      *> preamble)). An output test: the program must translate and run
      *> at 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/g-99.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REELPRB.
      * 1985 III.2 p245/p320/p327: reel, unit and volume are one term,
      * a portion of a medium whose dimensions the implementor fixes.
      * CLOSE REEL and CLOSE UNIT alike complete successfully on an
      * output file and the writes that follow them succeed: on a
      * reel/unit medium a reel swap occurs and the file stays open, on
      * a non-reel/unit medium nothing else happens (VII.4.2.4 GR3 F).
      * kb/Work PB6897: the status shows only its class, 0 (07 on a
      * non-reel/unit medium, 00 on a reel/unit one, VII.1.3.5; which
      * the ASSIGN literal names is the implementor's, VII.2.3.4 GR3),
      * and no READ follows a CLOSE REEL or UNIT of the input file: on a
      * reel/unit medium "the file position indicator is set to indicate
      * that no next reel/unit exists" (VII.4.2.4 GR3 F), so what the
      * READ returns is the medium's.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "reel.dat"
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD SF.
       01 SREC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       01 STS PIC X(8) VALUE SPACES.
       01 SEQ PIC X(12) VALUE SPACES.
       01 FAILS PIC 99 VALUE 0.
       01  FAILS-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SF.
           MOVE "AAAA" TO SREC. WRITE SREC.
           CLOSE SF REEL.
           MOVE ST (1:1) TO STS (1:1).
           MOVE "BBBB" TO SREC. WRITE SREC.
           MOVE ST TO STS (2:2).
           CLOSE SF UNIT.
           MOVE ST (1:1) TO STS (4:1).
           MOVE "CCCC" TO SREC. WRITE SREC.
           MOVE ST TO STS (5:2).
           CLOSE SF.
           MOVE ST TO STS (7:2).
           OPEN INPUT SF.
           READ SF AT END ADD 1 TO FAILS.
           MOVE SREC TO SEQ (1:4).
           READ SF AT END ADD 1 TO FAILS.
           MOVE SREC TO SEQ (5:4).
           READ SF AT END ADD 1 TO FAILS.
           MOVE SREC TO SEQ (9:4).
           CLOSE SF.
           DISPLAY "STATUS [" STS "] DATA [" SEQ "]".
           IF STS NOT = "00000000" ADD 1 TO FAILS.
           IF SEQ NOT = "AAAABBBBCCCC" ADD 1 TO FAILS.
           IF FAILS = 0
               DISPLAY "REEL PASS"
           ELSE
               MOVE FAILS TO FAILS-E
               DISPLAY "REEL FAIL " FAILS-E.
           STOP RUN.
