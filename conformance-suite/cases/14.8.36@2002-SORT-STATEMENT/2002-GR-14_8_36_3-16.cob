      *>--- conformance-case
      *> id: 2002-GR-14_8_36_3-16
      *> rules: [2002-GR-14.8.36.3-16, 2014-GR-14.9.36.3-17,
      *>    2014-GR-14.9.36.3-16]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.3 GR16 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "SORTP"
           DISPLAY "RETURNED"
           CALL "SORTP"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "SRTWRK".
       DATA DIVISION.
       FILE SECTION.
       SD SFILE.
       01 SREC PIC X(3).
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 9.
       01 FLG PIC X VALUE "Y".
       01 EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SE-1.
           DISPLAY "IN DECL"
           GOBACK.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M-1.
           SORT SFILE ON ASCENDING KEY SREC
               INPUT PROCEDURE IN-PROC
               OUTPUT PROCEDURE OUT-PROC
           DISPLAY "AFTER SORT"
           GOBACK.
       IN-PROC SECTION.
       I-1.
           IF FLG = "Y"
               MOVE "N" TO FLG
               MOVE "AAA" TO SREC
               RELEASE SREC
               ADD 1 TO N
           ELSE
               MOVE "BBB" TO SREC
               RELEASE SREC
           END-IF.
       OUT-PROC SECTION.
       O-1.
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SFILE
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY SREC
               END-RETURN
           END-PERFORM.
       END PROGRAM SORTP.
