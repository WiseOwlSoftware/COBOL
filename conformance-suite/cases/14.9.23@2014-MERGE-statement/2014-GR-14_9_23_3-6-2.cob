      *>--- conformance-case
      *> id: 2014-GR-14_9_23_3-6-2
      *> rules: [2014-GR-14.9.23.3-6, 2002-GR-14.8.23.3-6,
      *>    GR-14.9.24.4-6, 2002-GR-14.5.12.1.5-T14.112,
      *>    2014-GR-14.6.12.1.5-T14.123, GR-14.6.13.1.6-T13.148]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.23.3 GR6 (MERGE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> GR6: the second record of F2 is out of descending order,
      *> so "the EC-SORT-MERGE-SEQUENCE exception condition is set to
      *> exist" and "the results of the merge operation are undefined".
      *> The records are not shown, and the USE procedure ends the run
      *> unit: when the merge meets the record is not said. Fails if the
      *> condition is not set to exist (AFTER).
       >>TURN EC-SORT-MERGE-SEQUENCE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G6DSC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G6DSC1.dat".
           SELECT F2 ASSIGN TO "G6DSC2.dat".
           SELECT SM ASSIGN TO "G6DSCs.tmp".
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
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE "C" TO F1-REC. WRITE F1-REC.
           MOVE "A" TO F1-REC. WRITE F1-REC.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "A" TO F2-REC. WRITE F2-REC.
           MOVE "B" TO F2-REC. WRITE F2-REC.
           CLOSE F2.
           MERGE SM ON DESCENDING KEY SM-REC
               USING F1 F2 OUTPUT PROCEDURE OP.
           DISPLAY "AFTER".
           STOP RUN.
       OP SECTION.
       OP-P.
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SM AT END MOVE "Y" TO EOF-SW
               NOT AT END CONTINUE
               END-RETURN
           END-PERFORM.
