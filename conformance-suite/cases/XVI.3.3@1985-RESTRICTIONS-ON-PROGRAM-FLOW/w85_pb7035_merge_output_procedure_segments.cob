      *>--- conformance-case
      *> id: w85_pb7035_merge_output_procedure_segments
      *> rules: [1985-SR-XVI.3.3.3-1, 1985-SR-XVI.3.3.3-2,
      *>    1985-SR-XVI.3.3.3-L2.1, 1985-SR-XVI.3.3.3-L2.2]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> 85-only witness (kb/Work PB7035): the four legal placements
      *> of a MERGE's output procedure. §1985:XVI.3.3.3 "If the MERGE
      *> statement appears in a section that is not in an independent
      *> segment, then any output procedure referenced by that MERGE
      *> statement must appear: (1) Totally within non-independent
      *> segments, or (2) Wholly contained in a single independent
      *> segment." and "If a MERGE statement appears in an
      *> independent segment, then any output procedure referenced by
      *> that MERGE statement must be contained: (1) Totally within
      *> non-independent segments, or (2) Wholly within the same
      *> independent segment as that MERGE statement."
      *> MA (segment 10) names OA THRU OB, segments 20 and 30:
      *>   non-independent, (1). MC (segment 15) names OI, the sole
      *>   section of independent segment 80: (2). MD (segment 60,
      *>   independent) names OA THRU OB: (1). ME (segment 70,
      *>   independent) names OE, in segment 70: its own segment.
      *> Each MERGE merges AAAA, CCCC (file 1) with BBBB (file 2), so
      *> its output procedure returns AAAA, BBBB, CCCC: §1985:XI.4.1.1
      *> "makes records available, in merged order, to an output
      *> procedure".
      *> PB6853: the program fixes its collating sequence, ISO-SEQ
      *> (STANDARD-1), so every key comparison reads a place the
      *> program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7035M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "P7035MI1".
           SELECT IN2 ASSIGN TO "P7035MI2".
           SELECT SD-FILE ASSIGN TO "P7035MWK".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(4).
       FD  IN2.
       01  IN2-REC PIC X(4).
       SD  SD-FILE.
       01  SD-REC.
           05 SD-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           OPEN OUTPUT IN1 IN2.
           MOVE "AAAA" TO IN1-REC. WRITE IN1-REC.
           MOVE "CCCC" TO IN1-REC. WRITE IN1-REC.
           MOVE "BBBB" TO IN2-REC. WRITE IN2-REC.
           CLOSE IN1 IN2.
           GO TO MA-1.
       MA-SEC SECTION 10.
       MA-1.
           MERGE SD-FILE ON ASCENDING KEY SD-KEY
               USING IN1 IN2
               OUTPUT PROCEDURE IS OA THRU OB.
           DISPLAY "MA DONE".
           GO TO MC-1.
       MC-SEC SECTION 15.
       MC-1.
           MERGE SD-FILE ON ASCENDING KEY SD-KEY
               USING IN1 IN2
               OUTPUT PROCEDURE IS OI.
           DISPLAY "MC DONE".
           GO TO MD-1.
       OA SECTION 20.
       OA-1.
           RETURN SD-FILE AT END GO TO OB-1.
           DISPLAY "OA " SD-KEY.
           GO TO OA-1.
       OB SECTION 30.
       OB-1.
           EXIT.
       MD-SEC SECTION 60.
       MD-1.
           MERGE SD-FILE ON ASCENDING KEY SD-KEY
               USING IN1 IN2
               OUTPUT PROCEDURE IS OA THRU OB.
           DISPLAY "MD DONE".
           GO TO ME-1.
       ME-SEC SECTION 70.
       ME-1.
           MERGE SD-FILE ON ASCENDING KEY SD-KEY
               USING IN1 IN2
               OUTPUT PROCEDURE IS OE.
           DISPLAY "ME DONE".
           STOP RUN.
       OE SECTION 70.
       OE-1.
           RETURN SD-FILE AT END GO TO OE-X.
           DISPLAY "OE " SD-KEY.
           GO TO OE-1.
       OE-X.
           EXIT.
       OI SECTION 80.
       OI-1.
           RETURN SD-FILE AT END GO TO OI-X.
           DISPLAY "OI " SD-KEY.
           GO TO OI-1.
       OI-X.
           EXIT.
