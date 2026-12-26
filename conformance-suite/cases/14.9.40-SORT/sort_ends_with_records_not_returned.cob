      *>--- conformance-case
      *> id: sort_ends_with_records_not_returned
      *> rules: [GR-14.9.40.4-14, 2014-GR-14.9.36.3-14,
      *>    2002-GR-14.8.36.3-13, 1985-GR-XI.4.4.4-11]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.4 GR14: "When control passes to that return
      *> mechanism, the mechanism provides for the termination of the
      *> sort and then passes control to the next executable statement
      *> after the SORT statement." The rule of each earlier edition is
      *> the same (§2014:14.9.36.3 GR14, §2002:14.8.36.3 GR13,
      *> §1985:XI.4.4.4 GR11). The first output procedure executes one
      *> RETURN statement and ends, though 2 and 3 are not returned.
      *> The sort is terminated, so the second SORT statement of the
      *> same file has the records of its own input procedure alone, 4
      *> and 5, and then the at end condition. A compiler that leaves
      *> the records not returned in the sort file shows 2 and 3 too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTUNRET.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "srtunret.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SF-REC.
           05  SF-K PIC 9.
           05  SF-T PIC X(3).
       WORKING-STORAGE SECTION.
       01  DONE PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           SORT SF ON ASCENDING KEY SF-K
               INPUT PROCEDURE IS FEED-1
               OUTPUT PROCEDURE IS TAKE-ONE.
           DISPLAY "AFTER 1".
           SORT SF ON ASCENDING KEY SF-K
               INPUT PROCEDURE IS FEED-2
               OUTPUT PROCEDURE IS TAKE-ALL.
           DISPLAY "AFTER 2".
           STOP RUN.
       FEED-1 SECTION.
       FEED-1-P.
           MOVE "3 T1" TO SF-REC.
           RELEASE SF-REC.
           MOVE "1 T1" TO SF-REC.
           RELEASE SF-REC.
           MOVE "2 T1" TO SF-REC.
           RELEASE SF-REC.
       FEED-2 SECTION.
       FEED-2-P.
           MOVE "5 T2" TO SF-REC.
           RELEASE SF-REC.
           MOVE "4 T2" TO SF-REC.
           RELEASE SF-REC.
       TAKE-ONE SECTION.
       TAKE-ONE-P.
           RETURN SF
               AT END DISPLAY "EARLY END"
               NOT AT END DISPLAY SF-REC
           END-RETURN.
       TAKE-ALL SECTION.
       TAKE-ALL-P.
           PERFORM UNTIL DONE = "Y"
               RETURN SF
                   AT END DISPLAY "AT END" MOVE "Y" TO DONE
                   NOT AT END DISPLAY SF-REC
               END-RETURN
           END-PERFORM.
