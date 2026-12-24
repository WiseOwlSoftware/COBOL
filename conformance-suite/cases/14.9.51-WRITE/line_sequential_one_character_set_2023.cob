      *>--- conformance-case
      *> id: line_sequential_one_character_set_2023
      *> rules: [GR-14.9.51.4-23, GR-14.9.30.4-16]
      *> accept: {from: 2023}
      *> requires: [A.3-34, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.4 GR23 (status 71 for a WRITE) and
      *> §2023:14.9.30.4 GR16 (status 09 for a READ) speak of one
      *> implementor-defined character set for a line sequential file.
      *> Whatever it is, a character is in it or not: either the WRITE
      *> has status 71 and the file holds no record, or the WRITE is
      *> successful and the READ of the record has not status 09.
      *> Fails if a WRITE with status 71 writes the record, if a WRITE
      *> accepts a character that its READ reports, or if the status is
      *> a third one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSONESET23.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L ASSIGN TO "LSSET.DAT"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  L.
       01  R PIC X(8).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       01  W-ST PIC XX.
       01  EOF-SW PIC X.
       01  N-READ PIC 9.
       01  BAD-SW PIC X.
       01  C PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       L-USE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON L.
       L-USE-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE LOW-VALUE TO C.
           PERFORM ONE-CHARACTER.
           MOVE HIGH-VALUE TO C.
           PERFORM ONE-CHARACTER.
           MOVE X"01" TO C.
           PERFORM ONE-CHARACTER.
           MOVE X"09" TO C.
           PERFORM ONE-CHARACTER.
           MOVE X"1B" TO C.
           PERFORM ONE-CHARACTER.
           MOVE X"7F" TO C.
           PERFORM ONE-CHARACTER.
           STOP RUN.
       ONE-CHARACTER.
           MOVE "N" TO EOF-SW BAD-SW.
           MOVE 0 TO N-READ.
           OPEN OUTPUT L.
           MOVE "ABxCD" TO R.
           MOVE C TO R(3:1).
           WRITE R.
           MOVE ST TO W-ST.
           CLOSE L.
           OPEN INPUT L.
           PERFORM READ-ONE UNTIL EOF-SW = "Y".
           CLOSE L.
           EVALUATE TRUE
               WHEN W-ST = "71" AND N-READ = 0
                   DISPLAY "ONE SET"
               WHEN W-ST = "00" AND N-READ > 0 AND BAD-SW = "N"
                   DISPLAY "ONE SET"
               WHEN OTHER
                   DISPLAY "WRITE " W-ST " READ 09 " BAD-SW
           END-EVALUATE.
       READ-ONE.
           READ L
               AT END
                   MOVE "Y" TO EOF-SW
               NOT AT END
                   ADD 1 TO N-READ
                   IF ST = "09" MOVE "Y" TO BAD-SW END-IF
           END-READ.
