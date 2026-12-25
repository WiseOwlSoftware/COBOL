      *>--- conformance-case
      *> id: suite85_reversed_where_it_may_not_apply
      *> rules: [1985-GR-VII.4.3.4-10]
      *> accept: [85]
      *> requires: [open-reversed-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.3.4 GR10: "The NO REWIND and REVERSED phrases will
      *> be ignored if they do not apply to the storage medium on
      *> which the file resides." The OPEN with REVERSED is therefore
      *> successful on every medium, and each record is read once: in
      *> the order written where the phrase is ignored, from the last
      *> to the first where it applies (GR12). The implementor's
      *> medium decides which, so one line stands for both orders. The
      *> RECORD DELIMITER clause of F2 names another method than the
      *> default one of F1, so two media are tried.
      *> Fails if a phrase that does not apply makes the OPEN
      *> unsuccessful, or leaves the file at its end with nothing to
      *> read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85REV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "s85rev1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS W-ST.
           SELECT F2 ASSIGN TO "s85rev2.dat"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS SUITE-RECORD-DELIMITER
               FILE STATUS IS W-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(3).
       FD  F2 RECORD IS VARYING IN SIZE FROM 1 TO 3 CHARACTERS.
       01  F2-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  W-ST PIC XX.
       01  SEEN PIC X(10) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1 F2.
       ERR-P.
           DISPLAY "UNSUCCESSFUL " W-ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           MOVE "ONE" TO F1-REC F2-REC.
           WRITE F1-REC.
           WRITE F2-REC.
           MOVE "TWO" TO F1-REC F2-REC.
           WRITE F1-REC.
           WRITE F2-REC.
           MOVE "TRE" TO F1-REC F2-REC.
           WRITE F1-REC.
           WRITE F2-REC.
           CLOSE F1 F2.
           OPEN INPUT F1 REVERSED.
           DISPLAY "F1 OPEN " W-ST.
           READ F1 AT END MOVE "???" TO F1-REC.
           MOVE F1-REC TO SEEN (1:3).
           READ F1 AT END MOVE "???" TO F1-REC.
           MOVE F1-REC TO SEEN (4:3).
           READ F1 AT END MOVE "???" TO F1-REC.
           MOVE F1-REC TO SEEN (7:3).
           READ F1 AT END MOVE "E" TO SEEN (10:1).
           CLOSE F1.
           PERFORM SHOW-P.
           OPEN INPUT F2 REVERSED.
           DISPLAY "F2 OPEN " W-ST.
           READ F2 AT END MOVE "???" TO F2-REC.
           MOVE F2-REC TO SEEN (1:3).
           READ F2 AT END MOVE "???" TO F2-REC.
           MOVE F2-REC TO SEEN (4:3).
           READ F2 AT END MOVE "???" TO F2-REC.
           MOVE F2-REC TO SEEN (7:3).
           READ F2 AT END MOVE "E" TO SEEN (10:1).
           CLOSE F2.
           PERFORM SHOW-P.
           STOP RUN.
       SHOW-P.
           IF SEEN = "ONETWOTREE" OR SEEN = "TRETWOONEE"
               DISPLAY "THE RECORDS IN ORDER OR REVERSED"
           ELSE
               DISPLAY "SEEN " SEEN.
           MOVE SPACES TO SEEN.
