      *>--- conformance-case
      *> id: pb5915_line_delimited_rewrite_size-use-85
      *> rules: [1985-GR-VII.4.5.4-10]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.5.4 GR10: "is not equal to the number of
      *> character positions in the record being replaced"
      *> A REWRITE of a record of the size of the record it replaces
      *> succeeds (00) and replaces it; of another size it is refused
      *> with the record unchanged, status 44.
      *> Sibling of the withdrawn
      *> pb5915_line_delimited_rewrite_size_85 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5915AU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5915AU.DAT"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
               DEPENDING ON RL.
       01  R           PIC X(20).
       WORKING-STORAGE SECTION.
       01  FS          PIC XX.
       01  RL          PIC 99.
       01  EOFF        PIC X VALUE "N".
       01  RL-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1-P.
           DISPLAY "USE " FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "ALPHA" TO R. MOVE 5 TO RL. WRITE R.
           MOVE "BRAVO" TO R. MOVE 5 TO RL. WRITE R.
           MOVE "FIFTEENCHARSXYZ" TO R. MOVE 15 TO RL. WRITE R.
           MOVE "DELTA" TO R. MOVE 5 TO RL. WRITE R.
           CLOSE F.
           OPEN I-O F.
           READ F AT END
           DISPLAY "EOF" END-READ.
           MOVE "ALPHX" TO R. MOVE 5 TO RL.
           REWRITE R.
           DISPLAY "EQUAL " FS.
           CLOSE F.
           OPEN INPUT F.
           PERFORM UNTIL EOFF = "Y"
               MOVE SPACES TO R
               READ F AT END MOVE "Y" TO EOFF
               NOT AT END
               MOVE RL TO RL-E
               DISPLAY FS " " RL-E " [" R "]"
               END-READ
           END-PERFORM.
           CLOSE F.
           OPEN I-O F.
           READ F AT END
           DISPLAY "EOF" END-READ.
           MOVE "XYZ" TO R. MOVE 3 TO RL.
           REWRITE R.
           DISPLAY "UNREACHED".
           STOP RUN.
