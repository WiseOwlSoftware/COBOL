      *>--- conformance-case
      *> id: comment_lines_in_the_listing
      *> rules: [2002-GR-6.2.6.1-p2, 2014-GR-6.3.6.1-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.6.1 p2 and §2014:6.3.6.1 p2: "If a source listing is
      *> being produced, a comment line identified by the fixed comment
      *> indicator slant (/) causes page ejection followed by printing
      *> of the comment line"; one with the asterisk is "printed at the
      *> next available line position of the listing". Whether there is
      *> a listing is the implementor's (§2002:7.2.15.2 GR1). WiseOwl
      *> COBOL writes one on request; the program is compiled with it
      *> and reads it.
      *> Fails if a page does not begin at the slant line, if one
      *> begins at the asterisk line, or if one of the lines is lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMTLST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LST ASSIGN TO "comment_lines_in_the_listing.lst".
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
       01 M-ONE PIC X.
      * @@ ASTERISK
       01 M-TWO PIC X.
      / @@ SLANT
       01 M-THREE PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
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
           INSPECT L TALLYING T FOR ALL "01 M-" ALL "@@"
           IF T > 0 AND L (24:4) NOT = SPACES
               IF PG = "Y" AND L (25:8) NOT = "01 M-ONE"
                   DISPLAY "NEW PAGE"
               END-IF
               MOVE "N" TO PG
               DISPLAY L (24:30)
           END-IF.
