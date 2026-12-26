      *>--- conformance-case
      *> id: 2014-GR-14_9_23_3-6-3
      *> rules: [2014-GR-14.9.23.3-6, 2002-GR-14.8.23.3-6,
      *>    GR-14.9.24.4-6]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.23.3 GR6 (MERGE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> GR6, the order asked for is that of the DESCENDING phrase, and
      *> the records of both files have it. Fails if the exception
      *> condition is set to exist (SEQUENCE), or the merged order is
      *> another one.
       >>TURN EC-SORT-MERGE-SEQUENCE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G6DIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G6DIN1.dat".
           SELECT F2 ASSIGN TO "G6DIN2.dat".
           SELECT SM ASSIGN TO "G6DINs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X.
       FD F2.
       01 F2-REC PIC X.
       SD SM.
       01 SM-REC PIC X.
       WORKING-STORAGE SECTION.
       01 EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-SEQUENCE.
       H-P.
           DISPLAY "SEQUENCE".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE "C" TO F1-REC. WRITE F1-REC.
           MOVE "A" TO F1-REC. WRITE F1-REC.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "B" TO F2-REC. WRITE F2-REC.
           MOVE "A" TO F2-REC. WRITE F2-REC.
           CLOSE F2.
           MERGE SM ON DESCENDING KEY SM-REC
               USING F1 F2 OUTPUT PROCEDURE OP.
           DISPLAY "AFTER".
           STOP RUN.
       OP SECTION.
       OP-P.
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SM AT END MOVE "Y" TO EOF-SW
               NOT AT END DISPLAY SM-REC
               END-RETURN
           END-PERFORM.
