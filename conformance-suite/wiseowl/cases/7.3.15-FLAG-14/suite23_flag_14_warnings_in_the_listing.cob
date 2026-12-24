      *>--- conformance-case
      *> id: suite23_flag_14_warnings_in_the_listing
      *> rules: [GR-7.3.15.4-2, GR-7.3.15.4-3, GR-7.3.15.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.15.4 GR5: "the default for all options is off", so
      *> E1 is not flagged. GR2: ON enables an option for the text that
      *> follows until a directive turns that option, or all options,
      *> off: E2 and E3 are flagged, E3 after OFF for another option.
      *> GR3: E4 stands after OFF for the option, E5 after ALL ON
      *> (flagged for VALUE-ZERO and for NUM-ED-ZERO-FIGCONST), E6
      *> after ALL OFF.
      *> The program reads its own listing (option listing=on,
      *> <id>.lst) and shows, for each warning of the directive, the
      *> entry it stands under.
      *> Fails if a clause before the first directive or after OFF is
      *> flagged, or one after ON is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LST ASSIGN TO
               "suite23_flag_14_warnings_in_the_listing.lst".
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
       01 W-LAST PIC X(5) VALUE SPACES.
       01 E1 PIC ZZ9 VALUE ZERO.
       >>FLAG-14 VALUE-ZERO ON
       01 E2 PIC ZZ9 VALUE ZERO.
       >>FLAG-14 READ-PREVIOUS OFF
       01 E3 PIC ZZ9 VALUE ZERO.
       >>FLAG-14 VALUE-ZERO OFF
       01 E4 PIC ZZ9 VALUE ZERO.
       >>FLAG-14 ALL ON
       01 E5 PIC ZZ9 VALUE ZERO.
       >>FLAG-14 ALL OFF
       01 E6 PIC ZZ9 VALUE ZERO.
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
           INSPECT L TALLYING T FOR ALL "COBOL1621"
           IF L (25:4) = "01 E"
               MOVE L (25:5) TO W-LAST
           END-IF
           IF T > 0 AND L (18:3) = "==>"
               DISPLAY W-LAST
           END-IF.
