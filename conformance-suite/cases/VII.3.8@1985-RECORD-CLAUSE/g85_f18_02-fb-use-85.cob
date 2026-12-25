      *>--- conformance-case
      *> id: g85_f18_02-fb-use-85
      *> rules: [1985-GR-VII.3.8.4-6]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.3.8.4 GR6: "the minimum number of character
      *> positions to be contained in any record of the file is equal
      *> to the least number of character positions described for a
      *> record in that file"
      *> §1985:VII.3.8.4 GR10: "the output statement is unsuccessful"
      *> With no integer-2 the minimum record size is the least
      *> number of positions described for a record, here 7; a record
      *> of 6 positions is refused 44. The least record is neither the
      *> first nor the last of the three (15, 7 and 12), so it fails if
      *> one of those two gives the minimum.
      *> Sibling of the withdrawn g85_f18_02 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1802B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FB ASSIGN TO "g85f1802ub.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  FB
           RECORD IS VARYING IN SIZE TO 20 CHARACTERS
               DEPENDING ON LB.
       01  RB1 PIC X(15).
       01  RB2 PIC X(7).
       01  RB3 PIC X(12).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  LB PIC 99.
       01  K  PIC 9.
       01  K-E PIC X.
       01  LB-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FB.
       D1-P.
           DISPLAY "USE " FS.
           STOP RUN.
       END DECLARATIVES.
       P0 SECTION.
       P0-A.
           OPEN OUTPUT FB.
           MOVE ALL "G" TO RB1.
           MOVE 7 TO LB.
           WRITE RB1.
           DISPLAY "FB 07 " FS.
           CLOSE FB.
           OPEN INPUT FB.
           MOVE 0 TO K.
       P3.
           READ FB AT END GO TO P4.
           ADD 1 TO K.
           MOVE K TO K-E
           MOVE LB TO LB-E
           DISPLAY "B" K-E " " LB-E " " RB1 (1:LB).
           GO TO P3.
       P4.
           MOVE K TO K-E
           DISPLAY "FB END " K-E.
           CLOSE FB.
           OPEN OUTPUT FB.
           MOVE 6 TO LB.
           WRITE RB1.
           DISPLAY "UNREACHED".
           STOP RUN.
