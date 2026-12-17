      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-7
      *> rules: [2002-SR-A.2.6.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.2 SR7 (SEND statement). A refusal: the rule forbids
      *> line 18 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL6171 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT.
       01 OUT-REC.
          02 DEST-COUNT PIC 9(4).
          02 TEXT-LEN PIC 9(4).
          02 STAT-KEY PIC XX.
          02 ERR-KEY PIC X.
          02 SYM-DEST PIC X(12).
       PROCEDURE DIVISION.
           MOVE 1 TO DEST-COUNT
           MOVE 5 TO TEXT-LEN
           MOVE "TERM1" TO SYM-DEST
           SEND OUT-CD FROM FUNCTION LENGTH(WS-MSG)
           STOP RUN.
