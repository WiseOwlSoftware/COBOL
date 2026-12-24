      *>--- conformance-case
      *> id: suite23_directives_in_the_listing
      *> rules: [GR-7.1-p6, GR-6.3.7.2-p2, GR-7.3.18.3-1,
      *>    GR-7.3.18.3-2, GR-7.3.18.3-3, GR-7.3.18.3-4,
      *>    GR-7.3.18.3-5, GR-7.3.19.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.18.3 GR1: "Whether the compiler produces a source
      *> listing is implementor-defined." WiseOwl COBOL writes one on
      *> request, after the compilation, with the directives that the
      *> text manipulation stage met; the program is compiled with it
      *> and reads it.
      *> GR2: the default is LISTING ON, so M-ONE is listed. GR3: each
      *> LISTING directive is listed, also under OFF. GR4: M-TWO is not
      *> listed, GR5: M-THREE is. §2023:7.3.19.4 GR2: PAGE "shall cause
      *> page ejection followed by listing of the PAGE directive".
      *> §2023:6.3.7.2: a comment line with the slant "causes page
      *> ejection followed by printing of the comment line"; one with
      *> the asterisk is "printed at the next available line position".
      *> Fails if a line is listed that shall not be or is missing, or
      *> if a page does not begin where it shall.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23LSTG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LST ASSIGN TO
               "suite23_directives_in_the_listing.lst".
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
       >>LISTING OFF
       01 M-TWO PIC X.
       >>LISTING OFF
       >>LISTING ON
       01 M-THREE PIC X.
       >>PAGE @@
       01 M-FOUR PIC X.
      * @@ ASTERISK
      / @@ SLANT
       01 M-FIVE PIC X.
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
           INSPECT L TALLYING T FOR ALL "01 M-" ALL "@@" ALL ">>LIST"
           IF T > 0 AND L (24:4) NOT = SPACES
               IF PG = "Y" AND L (25:8) NOT = "01 M-ONE"
                   DISPLAY "NEW PAGE"
               END-IF
               MOVE "N" TO PG
               DISPLAY L (24:30)
           END-IF.
