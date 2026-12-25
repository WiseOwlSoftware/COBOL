      *>--- conformance-case
      *> id: g85_f18_03-use-85
      *> rules: [1985-GR-VII.3.8.4-8, 1985-GR-VII.3.8.4-9,
      *>    1985-GR-VII.3.8.4-11, 1985-GR-VII.4.5.4-10,
      *>     1985-GR-VII.1.3.5-4, 1985-GR-VII.1.3.5-L2.4,
      *>    GR-13.18.43.4-12, 2002-GR-13.16.41.3-13,
      *>    2014-GR-13.18.43.3-13, GR-13.18.43.4-13, GR-13.18.43.4-11,
      *>    GR-13.18.43.4-15]
      *> accept: {from: 85}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.3.8.4 GR8: "the number of character positions in
      *> the record must be placed into the data item referenced by
      *> data-name-1 before any RELEASE, REWRITE, or WRITE statement
      *> is executed"
      *> §1985:VII.4.5.4 GR10: "is not equal to the number of
      *> character positions in the record being replaced"
      *> The length item is set before each WRITE, REWRITE or RELEASE
      *> and is left alone by them and by an unsuccessful READ; a
      *> REWRITE of 6 positions over a record of 4 is refused 44.
      *> Sibling of the withdrawn g85_f18_03 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1803U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FC ASSIGN TO "g85f1803.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT SF ASSIGN TO "g85f1803s.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  FC
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
               DEPENDING ON LC.
       01  RC PIC X(10).
       SD  SF
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
               DEPENDING ON LS.
       01  SR.
           02  SK PIC X.
           02  SREST PIC X(9).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  LC PIC 99.
       01  LS PIC 99.
       01  LC-E PIC Z9.
       01  LS-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       FC-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FC.
       FC-ERR-P.
           DISPLAY "USE " FS.
           STOP RUN.
       END DECLARATIVES.
       P0 SECTION.
       P0-A.
           OPEN OUTPUT FC.
           MOVE "ABCDEFGHIJ" TO RC.
           MOVE 4 TO LC.
           WRITE RC.
           MOVE LC TO LC-E
           DISPLAY "W1 " FS " " LC-E.
           MOVE "ABCDEFGHIJ" TO RC.
           MOVE 7 TO LC.
           WRITE RC.
           MOVE LC TO LC-E
           DISPLAY "W2 " FS " " LC-E.
           CLOSE FC.
           OPEN I-O FC.
           MOVE 0 TO LC.
           READ FC AT END
           DISPLAY "R1 END".
           MOVE LC TO LC-E
           DISPLAY "R1 " FS " " LC-E " " RC (1:LC).
           MOVE "WXYZ" TO RC (1:4).
           MOVE 4 TO LC.
           REWRITE RC.
           MOVE LC TO LC-E
           DISPLAY "RW " FS " " LC-E.
           MOVE 0 TO LC.
           READ FC AT END
           DISPLAY "R2 END".
           MOVE LC TO LC-E
           DISPLAY "R2 " FS " " LC-E " " RC (1:LC).
           CLOSE FC.
           OPEN INPUT FC.
           MOVE 0 TO LC.
           READ FC AT END
           DISPLAY "R3 END".
           MOVE LC TO LC-E
           DISPLAY "R3 " FS " " LC-E " " RC (1:LC).
           MOVE 0 TO LC.
           READ FC AT END
           DISPLAY "R4 END".
           MOVE LC TO LC-E
           DISPLAY "R4 " FS " " LC-E " " RC (1:LC).
           READ FC AT END
           DISPLAY "END " FS.
           CLOSE FC.
           SORT SF ON ASCENDING KEY SK
               INPUT PROCEDURE IS S-IN
               OUTPUT PROCEDURE IS S-OUT.
           OPEN I-O FC.
           READ FC AT END DISPLAY "UNREACHED END".
           MOVE 6 TO LC.
           REWRITE RC.
           DISPLAY "UNREACHED".
           STOP RUN.
       S-IN SECTION.
       S-IN-A.
           MOVE "XYZDEFGHIJ" TO SR.
           MOVE 6 TO LS.
           RELEASE SR.
           MOVE "ABCDEFGHIJ" TO SR.
           MOVE 3 TO LS.
           RELEASE SR.
       S-OUT SECTION.
       S-OUT-A.
           MOVE 0 TO LS.
           RETURN SF AT END
           DISPLAY "S1 END"
               NOT AT END
               MOVE LS TO LS-E
               DISPLAY "S1 " LS-E " " SR (1:LS)
           END-RETURN.
           MOVE 0 TO LS.
           RETURN SF AT END
           DISPLAY "S2 END"
               NOT AT END
               MOVE LS TO LS-E
               DISPLAY "S2 " LS-E " " SR (1:LS)
           END-RETURN.
           RETURN SF AT END
           DISPLAY "SORT END".
