      *>--- conformance-case
      *> id: 2002-GR-14_5_3-2
      *> rules: [2002-GR-14.5.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.3 GR2 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Suite rule:
      *> never DISPLAY an unedited numeric item; SORT-KEY PIC 9 is
      *> numeric and its DISPLAY form is the implementor's (14.9.11.4
      *> GR1). Fix: MOVE to PIC Z; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTCTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY PIC 9.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-KEY PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE SORT"
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           DISPLAY "AFTER SORT"
           STOP RUN.
       IN-PROC.
           DISPLAY "IN INPUT PROCEDURE"
           MOVE 3 TO SORT-KEY
           RELEASE SORT-REC
           MOVE 1 TO SORT-KEY
           RELEASE SORT-REC.
       OUT-PROC.
           DISPLAY "IN OUTPUT PROCEDURE"
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE SORT-KEY TO WS-KEY
                       DISPLAY "KEY " WS-KEY
               END-RETURN
           END-PERFORM.
