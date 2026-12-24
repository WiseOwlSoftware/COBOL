      *>--- conformance-case
      *> id: 2002-SR-14_8_32_2-3
      *> rules: [2002-SR-14.8.32.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.32.2 SR3 (RETURN statement). A refusal: the rule
      *> forbids line 28 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1994 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETINTO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SD-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SD-FILE.
       01  SD-REC-A          PIC X(4).
       01  SD-REC-N          PIC 9(4).
       WORKING-STORAGE SECTION.
       01  WS-REC            PIC X(4).
       01  WS-EOF            PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SD-FILE ON ASCENDING KEY SD-REC-A
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           MOVE "BBBB" TO SD-REC-A
           RELEASE SD-REC-A
           MOVE "AAAA" TO SD-REC-A
           RELEASE SD-REC-A.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SD-FILE INTO WS-REC
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY WS-REC
               END-RETURN
           END-PERFORM.
