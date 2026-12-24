      *>--- conformance-case
      *> id: suite23_display_directive_in_the_listing
      *> rules: [GR-7.1-T2.4, GR-7.3.12.4-1, GR-7.3.12.4-2,
      *>    GR-7.3.12.4-3, GR-7.3.12.4-4, GR-7.3.12.4-5,
      *>    GR-7.3.12.4-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.12.4 leaves the form of a DISPLAY directive's
      *> transfer to the implementor (GR1), and what it does without a
      *> listing (GR2); whether there is a listing is the implementor's
      *> too (§2023:7.3.18.3 GR1). WiseOwl COBOL writes a listing on
      *> request; the program is compiled with it and reads it.
      *> ONE: without UPON the listing is the default (GR6). TWO 3:
      *> several operands, in the order written (GR4). FOUR: UPON
      *> LISTING (GR5 a). FIVE is transferred "irrespective of whether
      *> it is suppressed by the LISTING directive" (GR2). No line
      *> comes from PARAMETER of a name without a value (GR3). The
      *> stage is that of text manipulation (§2023:7.1 leaves it to the
      *> implementor, docs/CONFORMANCE.md DOC-A.1-53): V is 6 for the
      *> directive between its two definitions, and nothing comes from
      *> a directive in an omitted branch.
      *> Fails if a transfer is lost, comes in another order, or is
      *> made for a name without a value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23DSPL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LST ASSIGN TO
               "suite23_display_directive_in_the_listing.lst".
       DATA DIVISION.
       FILE SECTION.
       FD LST.
       01 ONE-CH PIC X.
       WORKING-STORAGE SECTION.
       01 AT-END PIC X VALUE "N".
       01 N PIC 999 VALUE 0.
       01 T PIC 99.
       01 L PIC X(132) VALUE SPACES.
       01 PG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
       >>DISPLAY "ONE"
       >>DISPLAY "TWO" 1 + 2
       >>DISPLAY "FOUR" UPON LISTING
       >>LISTING OFF
       >>DISPLAY "FIVE"
       >>LISTING ON
       >>DISPLAY PARAMETER S23-NO-SUCH-VALUE
       >>DEFINE V AS 6
       >>IF V = 6
       >>DISPLAY "SIX"
       >>ELSE
       >>DISPLAY "OMITTED"
       >>END-IF
       >>DEFINE V AS 7 OVERRIDE
           OPEN INPUT LST
           PERFORM UNTIL AT-END = "Y"
               READ LST
                   AT END MOVE "Y" TO AT-END
                   NOT AT END
                       EVALUATE ONE-CH
                           WHEN X"0A"
                               PERFORM SHOW-LINE
                               MOVE SPACES TO L
                               MOVE 0 TO N
                           WHEN X"0C" MOVE "Y" TO PG
                           WHEN OTHER
                               IF N < 132
                                   ADD 1 TO N
                                   MOVE ONE-CH TO L (N:1)
                               END-IF
                       END-EVALUATE
               END-READ
           END-PERFORM
           CLOSE LST
           STOP RUN.
       SHOW-LINE.
           MOVE 0 TO T
           INSPECT L TALLYING T FOR ALL "DISPLAY: "
           IF T > 0 AND L (18:9) = "DISPLAY: "
               DISPLAY L (27:30)
           END-IF.
