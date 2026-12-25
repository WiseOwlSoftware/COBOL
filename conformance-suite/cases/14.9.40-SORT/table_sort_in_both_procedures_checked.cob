      *>--- conformance-case
      *> id: table_sort_in_both_procedures_checked
      *> rules: [GR-14.9.40.4-10, GR-14.9.40.4-13,
      *>    2014-GR-14.9.36.3-10, 2014-GR-14.9.36.3-13,
      *>    2002-GR-14.8.36.3-9, 2002-GR-14.8.36.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.4 GR10 (§2014:14.9.36.3 GR10, §2002:14.8.36.3
      *> GR9): "If the range of the input procedure causes the execution
      *> of any MERGE, RETURN, or format 1 SORT statements, the
      *> EC-SORT-MERGE-ACTIVE exception condition is set to exist". GR13
      *> (GR13, GR12) says it of the output procedure and MERGE, RELEASE
      *> or a format 1 SORT. A SORT of a table is of format 2: it sets
      *> nothing in either procedure, with checking on.
      *> The input procedure sorts 312 to 123 and releases 2 and 1, the
      *> output procedure sorts 213 to 321 and returns 1 and 2.
      *> Fails if any SORT statement in the range raises the condition:
      *> the procedure of the USE statement displays CAUGHT.
       >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSBOTH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "tsboth.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC 9.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE PIC 9 OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-ACTIVE.
       D-P.
           DISPLAY "CAUGHT"
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           SORT SW ON ASCENDING KEY SK
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS SHOW
           DISPLAY "END"
           STOP RUN.
       FEED SECTION.
       FEED-P.
           MOVE "312" TO TBL
           SORT TE ON ASCENDING KEY TE
           DISPLAY "INPUT " TBL
           MOVE 2 TO SK
           RELEASE SR
           MOVE 1 TO SK
           RELEASE SR.
       SHOW SECTION.
       SHOW-P.
           MOVE "213" TO TBL
           SORT TE ON DESCENDING KEY TE
           DISPLAY "OUTPUT " TBL
           PERFORM 2 TIMES
               RETURN SW
                   AT END DISPLAY "NO RECORD"
                   NOT AT END DISPLAY SR
               END-RETURN
           END-PERFORM.
