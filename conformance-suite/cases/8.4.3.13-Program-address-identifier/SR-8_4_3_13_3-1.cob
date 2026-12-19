      *>--- conformance-case
      *> id: SR-8_4_3_13_3-1
      *> rules: [SR-8.4.3.13.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.13.3 SR1 (Program-address-identifier). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the WEAK drafts (checked against the 2023 text,
      *> §2023:8.4.3.13.4 GR1) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Corrected by hand: Identifier-1 alphanumeric is the legal form.
      *> The 8-byte item holds 'SUBPROG ' with a trailing space; the
      *> text treats the content as a COBOL word (8.3.2.2) but never
      *> says trailing spaces are dropped, so make it exact.
      *> (§2023:8.4.3.13.4 GR1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME   PIC X(7) VALUE "SUBPROG".
       01 WS-PTR    USAGE PROGRAM-POINTER.
       01 WS-RESULT PIC 99   VALUE 0.
       01  WS-RESULT-E PIC Z9.
       PROCEDURE DIVISION.
           SET WS-PTR TO ADDRESS OF PROGRAM WS-NAME
           CALL WS-PTR USING BY REFERENCE WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY "RESULT " WS-RESULT-E
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-RESULT PIC 99.
       PROCEDURE DIVISION USING LS-RESULT.
           DISPLAY "SUB CALLED"
           MOVE 42 TO LS-RESULT
           GOBACK.
       END PROGRAM SUBPROG.
