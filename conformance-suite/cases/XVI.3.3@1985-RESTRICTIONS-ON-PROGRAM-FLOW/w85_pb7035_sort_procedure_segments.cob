      *>--- conformance-case
      *> id: w85_pb7035_sort_procedure_segments
      *> rules: [1985-SR-XVI.3.3.4-1, 1985-SR-XVI.3.3.4-2,
      *>    1985-SR-XVI.3.3.4-L2.1, 1985-SR-XVI.3.3.4-L2.2]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> 85-only witness (kb/Work PB7035): the four legal placements
      *> of a SORT's input and output procedures. §1985:XVI.3.3.4
      *> "If a SORT statement appears in a section that is not an
      *> independent segment, then any input procedures or output
      *> procedures referenced by that SORT statement must appear:
      *> (1) Totally within non-independent segments, or (2) Wholly
      *> contained in a single independent segment." and "If a SORT
      *> statement appears in an independent segment, then any input
      *> procedures or output procedures referenced by that SORT
      *> statement must be contained: (1) Totally within
      *> non-independent segments, or (2) Wholly within the same
      *> independent segment as that SORT statement."
      *> SA (segment 10) names IA and OA, segments 20 and 30:
      *>   non-independent, (1). SC (segment 15) names II and OI, both
      *>   in independent segment 80: (2). SD1 (segment 60,
      *>   independent) names IA and OA: (1). SE (segment 70,
      *>   independent) names IE and OE, both in segment 70: its own
      *>   segment.
      *> Every input procedure releases CCCC, AAAA, BBBB, so each
      *> output procedure returns AAAA, BBBB, CCCC: §1985:XI.4.4.1
      *> "sorts the records in the sort file on a set of specified
      *> keys".
      *> PB6853: the program fixes its collating sequence, ISO-SEQ
      *> (STANDARD-1), so every key comparison reads a place the
      *> program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7035S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SD-FILE ASSIGN TO "P7035SWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SD-FILE.
       01  SD-REC.
           05 SD-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO SA-1.
       SA-SEC SECTION 10.
       SA-1.
           SORT SD-FILE ON ASCENDING KEY SD-KEY
               INPUT PROCEDURE IS IA
               OUTPUT PROCEDURE IS OA.
           DISPLAY "SA DONE".
           GO TO SC-1.
       SC-SEC SECTION 15.
       SC-1.
           SORT SD-FILE ON ASCENDING KEY SD-KEY
               INPUT PROCEDURE IS II
               OUTPUT PROCEDURE IS OI.
           DISPLAY "SC DONE".
           GO TO SD1-1.
       IA SECTION 20.
       IA-1.
           MOVE "CCCC" TO SD-KEY. RELEASE SD-REC.
           MOVE "AAAA" TO SD-KEY. RELEASE SD-REC.
           MOVE "BBBB" TO SD-KEY. RELEASE SD-REC.
       OA SECTION 30.
       OA-1.
           RETURN SD-FILE AT END GO TO OA-X.
           DISPLAY "OA " SD-KEY.
           GO TO OA-1.
       OA-X.
           EXIT.
       SD1-SEC SECTION 60.
       SD1-1.
           SORT SD-FILE ON ASCENDING KEY SD-KEY
               INPUT PROCEDURE IS IA
               OUTPUT PROCEDURE IS OA.
           DISPLAY "SD1 DONE".
           GO TO SE-1.
       SE-SEC SECTION 70.
       SE-1.
           SORT SD-FILE ON ASCENDING KEY SD-KEY
               INPUT PROCEDURE IS IE
               OUTPUT PROCEDURE IS OE.
           DISPLAY "SE DONE".
           STOP RUN.
       IE SECTION 70.
       IE-1.
           MOVE "CCCC" TO SD-KEY. RELEASE SD-REC.
           MOVE "AAAA" TO SD-KEY. RELEASE SD-REC.
           MOVE "BBBB" TO SD-KEY. RELEASE SD-REC.
       OE SECTION 70.
       OE-1.
           RETURN SD-FILE AT END GO TO OE-X.
           DISPLAY "OE " SD-KEY.
           GO TO OE-1.
       OE-X.
           EXIT.
       II SECTION 80.
       II-1.
           MOVE "CCCC" TO SD-KEY. RELEASE SD-REC.
           MOVE "AAAA" TO SD-KEY. RELEASE SD-REC.
           MOVE "BBBB" TO SD-KEY. RELEASE SD-REC.
       OI SECTION 80.
       OI-1.
           RETURN SD-FILE AT END GO TO OI-X.
           DISPLAY "OI " SD-KEY.
           GO TO OI-1.
       OI-X.
           EXIT.
