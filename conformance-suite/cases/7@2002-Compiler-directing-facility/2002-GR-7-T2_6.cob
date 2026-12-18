      *>--- conformance-case
      *> id: 2002-GR-7-T2_6
      *> rules: [2002-GR-7-T2.6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 Table 2 row 6 (Compiler directing facility). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: What observable difference does a
      *> program show when LEAP-SECOND is processed at compilation
      *> rather than at text manipulation, given that both stages accept
      *> the directive? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>LEAP-SECOND OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEAPSEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DT PIC X(21).
       01 WS-SS PIC 99.
       PROCEDURE DIVISION.
           MOVE FUNCTION CURRENT-DATE TO WS-DT
           MOVE WS-DT(13:2) TO WS-SS
           IF WS-SS NOT > 60
               DISPLAY "LEAP-SECOND DIRECTIVE ACCEPTED"
           ELSE
               DISPLAY "BAD SECONDS"
           END-IF
           STOP RUN.
