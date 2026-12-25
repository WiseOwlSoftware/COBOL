      *>--- conformance-case
      *> id: 2002-SR-14_8_30_2-2-legal
      *> rules: [2002-SR-14.8.30.2-2, 2014-SR-14.9.30.2-2,
      *>    SR-14.9.32.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.30.2 SR2 (RELEASE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD-ALPHA IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD SORT-FILE.
       01 SORT-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-REC
               COLLATING SEQUENCE IS STD-ALPHA
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           RELEASE SORT-REC FROM FUNCTION UPPER-CASE("delta")
           RELEASE SORT-REC FROM FUNCTION UPPER-CASE("alpha")
           RELEASE SORT-REC FROM FUNCTION REVERSE("OMEGA").
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
             RETURN SORT-FILE
               AT END MOVE "Y" TO WS-EOF
               NOT AT END DISPLAY SORT-REC
             END-RETURN
           END-PERFORM.
