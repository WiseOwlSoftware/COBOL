      *>--- conformance-case
      *> id: GR-14_7_6-2
      *> rules: [GR-14.7.6-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.7.6 GR2 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-REC.
           05  X     PIC X(3) VALUE "ABC".
           05  C.
               10  C1 PIC X(2) VALUE "PQ".
               10  C2 PIC X(2) VALUE "RS".
           05  G.
               10  Y  PIC X VALUE "1".
               10  Z  PIC X VALUE "2".
       01  B-REC.
           05  X     PIC X(3).
           05  C     PIC X(4).
           05  G.
               10  Z  PIC X.
               10  Y  PIC X.
       PROCEDURE DIVISION.
           MOVE SPACES TO B-REC
           MOVE CORRESPONDING A-REC TO B-REC
           DISPLAY X OF B-REC
           DISPLAY C OF B-REC
           DISPLAY G OF B-REC
           DISPLAY B-REC
           STOP RUN.
