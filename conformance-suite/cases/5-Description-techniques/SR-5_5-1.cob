      *>--- conformance-case
      *> id: SR-5_5-1
      *> rules: [SR-5.5-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:5.5 SR1 (Description techniques). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.38.3 SR16) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  GRP.
           05  HDR PIC X VALUE "H".
           05  ELT PIC X(2) OCCURS 0 TO 3 TIMES DEPENDING ON N.
       01  LEN PIC 9.
       01  LEN-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(GRP) TO LEN
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           MOVE 3 TO N
           MOVE FUNCTION LENGTH(GRP) TO LEN
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           STOP RUN.
