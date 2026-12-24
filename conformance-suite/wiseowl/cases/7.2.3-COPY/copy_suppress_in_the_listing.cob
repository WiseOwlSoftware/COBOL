      *>--- conformance-case
      *> id: copy_suppress_in_the_listing
      *> rules: [GR-7.2.3.4-4, GR-7.2.3.4-5, 2002-GR-7.1.2.3-4,
      *>    2002-GR-7.1.2.3-5, 2014-GR-7.2.2.3-4, 2014-GR-7.2.2.3-5]
      *> accept: {from: 2002}
      *> files: [SUPLSTA.cpy, SUPLSTB.cpy, SUPLSTC.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.3.4 GR4 (§2002:7.1.2.3 GR4, §2014:7.2.2.3 GR4): "If
      *> the SUPPRESS phrase is specified, library text incorporated as
      *> a result of COPY statement processing is not listed. If a
      *> listing is being produced, the COPY statement itself is
      *> listed." GR5: after the copied text "the LISTING directive that
      *> is in effect for the COPY statement itself is considered to be
      *> in effect".
      *> Whether there is a listing is the implementor's (§2023:7.3.18.3
      *> GR1). WiseOwl COBOL writes one on request; the program is
      *> compiled with it and reads it. M-ONE is copied without SUPPRESS
      *> and listed, M-TWO with it and not listed. The third text turns
      *> the listing off, so M-THREE is not listed and M-FOUR, after the
      *> COPY statement, is.
      *> Fails if M-TWO is listed, or if a COPY statement or M-FOUR is
      *> missing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUPLST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LST ASSIGN TO "copy_suppress_in_the_listing.lst".
       DATA DIVISION.
       FILE SECTION.
       FD LST.
       01 ONE-CH PIC X.
       WORKING-STORAGE SECTION.
       01 AT-END PIC X VALUE "N".
       01 N PIC 999 VALUE 0.
       01 T PIC 99.
       01 L PIC X(132) VALUE SPACES.
       COPY SUPLSTA.
       COPY SUPLSTB SUPPRESS.
       COPY SUPLSTC.
       01 M-FOUR PIC X.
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
                           WHEN X"0C" CONTINUE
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
           INSPECT L TALLYING T
               FOR ALL "01 M-" ALL "COPY SUPLST" ALL ">>LIST"
           IF T > 0 AND L (24:1) = SPACE AND L (25:4) NOT = SPACE
               DISPLAY L (24:30)
           END-IF.
