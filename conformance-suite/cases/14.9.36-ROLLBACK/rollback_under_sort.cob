      *>--- conformance-case
      *> id: rollback_under_sort
      *> rules: [GR-14.9.36.4-2, GR-9.1.18.7-p2, RV-15.32.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-46, A.4.3]
      *> source-format: fixed
      *>---
      *> Fails if a ROLLBACK that a sort statement controls restores the
      *> data or raises nothing.
      *> §2023:14.9.36.4 GR2: "If this statement is attempted to be
      *> executed under the control of a recursive runtime element or a
      *> file SORT or MERGE statement, then the exception condition
      *> EC-FLOW-ROLLBACK is set to exist." SR2 forbids the statement in
      *> the input procedure itself, so the procedure performs a section
      *> outside its range.
      *> W is A at the COMMIT and B at the ROLLBACK. The declarative
      *> shows the condition and that W is not restored, and ends the
      *> run. ROLLBACK is the statement that caused the condition, by
      *> its name in Table 12 (§2023:15.32.3 RV3).
       >>TURN EC-FLOW-ROLLBACK CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBSORT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "rbsortw.tmp".
           SELECT G ASSIGN TO "rbsortg.dat".
       I-O-CONTROL.
           APPLY COMMIT ON W.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X.
       FD G.
       01 GR PIC X.
       WORKING-STORAGE SECTION.
       01 STM PIC X(31).
       01 W PIC X VALUE "A".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-ROLLBACK.
       U-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           MOVE FUNCTION EXCEPTION-STATEMENT TO STM
           DISPLAY STM
           DISPLAY "W " W
           STOP RUN.
       END DECLARATIVES.
       M SECTION.
       M-P.
           COMMIT
           MOVE "B" TO W
           SORT SW ON ASCENDING KEY SR
               INPUT PROCEDURE IS FEED
               GIVING G
           DISPLAY "SORTED"
           STOP RUN.
       FEED SECTION.
       FEED-P.
           MOVE "X" TO SR
           RELEASE SR
           PERFORM BACK.
       BACK SECTION.
       BACK-P.
           ROLLBACK
           DISPLAY "ROLLED BACK " W.
