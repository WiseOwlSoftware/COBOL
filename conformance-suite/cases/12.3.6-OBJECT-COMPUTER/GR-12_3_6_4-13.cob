      *>--- conformance-case
      *> id: GR-12_3_6_4-13
      *> rules: [GR-12.3.6.4-13, 2014-GR-12.3.5.3-13,
      *>    2014-GR-14.9.36.3-5, 2014-GR-8.1.4-p2, GR-8.1.5-p2,
      *>    2002-GR-8.1.4-p2, 2014-GR-8.1.4-p1, 2002-GR-8.1.4-p1,
      *>    2002-GR-12.2.5.3-13, 2002-GR-14.8.36.3-5, GR-14.9.40.4-5,
      *>    GR-8.1.5-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.3.6.4 GR13 (OBJECT-COMPUTER paragraph). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCSORT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS MYSEQ.
       SPECIAL-NAMES.
           ALPHABET MYSEQ IS "C" "B" "A"
           ALPHABET FWD IS "A" "B" "C".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SR PIC X.
       WORKING-STORAGE SECTION.
       01  WS-OUT PIC X(3).
       01  WS-I PIC 9.
       01  WS-EOF PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SR
               INPUT PROCEDURE IS P-IN
               OUTPUT PROCEDURE IS P-OUT
           DISPLAY WS-OUT
           SORT SORT-FILE ON ASCENDING KEY SR
               COLLATING SEQUENCE IS FWD
               INPUT PROCEDURE IS P-IN
               OUTPUT PROCEDURE IS P-OUT
           DISPLAY WS-OUT
           STOP RUN.
       P-IN.
           MOVE "B" TO SR
           RELEASE SR
           MOVE "A" TO SR
           RELEASE SR
           MOVE "C" TO SR
           RELEASE SR.
       P-OUT.
           MOVE SPACES TO WS-OUT
           MOVE 0 TO WS-I
           MOVE 0 TO WS-EOF
           PERFORM UNTIL WS-EOF = 1
               RETURN SORT-FILE
                   AT END
                       MOVE 1 TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-I
                       MOVE SR TO WS-OUT(WS-I:1)
               END-RETURN
           END-PERFORM.
