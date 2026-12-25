      *>--- conformance-case
      *> id: select_clauses_any_order_relative_and_sort
      *> rules: [SR-12.4.5.2-1, 2014-SR-12.4.4.2-1,
      *>    2002-SR-12.3.4.2-1, SR-12.4.5.2-9, 2014-SR-12.4.4.2-9,
      *>    2002-SR-12.3.4.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.2 SR1, under ALL FORMATS (§2014:12.4.4.2,
      *> §2002:12.3.4.2): "The clauses that follow the SELECT clause may
      *> appear in any order." RL is a format 2 entry with RELATIVE KEY
      *> first, ORGANIZATION IS RELATIVE last and ASSIGN before it; SRT
      *> is a format 4 entry with ORGANIZATION before ASSIGN.
      *> (l1c11_select_clause_any_order has formats 1 and 3.)
      *> Each clause must take effect: record 3 is written and read by
      *> RK, a READ of record 2, which was not written, sets ST to 23,
      *> and the SORT returns its records in ascending order.
      *> Fails if the entry of a relative or of a sort file has a fixed
      *> order of clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELORDRS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RL
               RELATIVE KEY IS RK
               FILE STATUS IS ST
               ACCESS MODE IS RANDOM
               ASSIGN TO "SELORDRS.REL"
               ORGANIZATION IS RELATIVE.
           SELECT SRT
               ORGANIZATION IS SEQUENTIAL
               ASSIGN TO "SELORDRS.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  RL.
       01  RL-REC PIC X(5).
       SD  SRT.
       01  SRT-REC PIC 9.
       WORKING-STORAGE SECTION.
       01  RK PIC 99.
       01  ST PIC XX.
       01  SORTED PIC X(3) VALUE SPACES.
       01  I PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RL
           MOVE 3 TO RK
           MOVE "THREE" TO RL-REC
           WRITE RL-REC INVALID KEY DISPLAY "WRITE ?" END-WRITE
           MOVE 1 TO RK
           MOVE "ONE" TO RL-REC
           WRITE RL-REC INVALID KEY DISPLAY "WRITE ?" END-WRITE
           CLOSE RL
           OPEN INPUT RL
           MOVE 3 TO RK
           READ RL INVALID KEY DISPLAY "READ ?" END-READ
           DISPLAY "RECORD 3 " RL-REC
           MOVE 2 TO RK
           READ RL INVALID KEY CONTINUE END-READ
           DISPLAY "RECORD 2 " ST
           CLOSE RL
           SORT SRT ON ASCENDING KEY SRT-REC
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           DISPLAY "SORTED " SORTED
           STOP RUN.
       IN-P.
           MOVE 2 TO SRT-REC
           RELEASE SRT-REC
           MOVE 3 TO SRT-REC
           RELEASE SRT-REC
           MOVE 1 TO SRT-REC
           RELEASE SRT-REC.
       OUT-P.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               RETURN SRT AT END MOVE 0 TO SRT-REC END-RETURN
               MOVE SRT-REC TO SORTED (I:1)
           END-PERFORM.
