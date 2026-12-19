      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-12
      *> rules: [2002-SR-14.8.36.2-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.2 SR12 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> SR12: relative file-name-2 "access mode shall be sequential or
      *> dynamic"; but the SORT on a PIC X key reads the native
      *> collating sequence, which is not settled by STANDARD-1; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRT12.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD1.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELDATA"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC              PIC X(5).
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY          PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF               PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE "PEACH" TO REL-REC
           WRITE REL-REC
           MOVE "APPLE" TO REL-REC
           WRITE REL-REC
           MOVE "MANGO" TO REL-REC
           WRITE REL-REC
           CLOSE REL-FILE
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               USING REL-FILE
               OUTPUT PROCEDURE IS SHOW-SORTED
           STOP RUN.
       SHOW-SORTED.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SORT-REC
               END-RETURN
           END-PERFORM.
