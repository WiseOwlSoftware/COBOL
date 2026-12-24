      *>--- conformance-case
      *> id: pb141_close_forms-use-85
      *> rules: [1985-GR-VII.4.2.4-3]
      *> accept: [85]
      *> requires: [A.3-28, A.3-29, A.3-30]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "the referenced file is on a non-reel/unit
      *> medium"
      *> The CLOSE formats REEL, UNIT FOR REMOVAL and WITH NO REWIND
      *> are successful on every category of file (§1985:VII.4.2.4
      *> GR2, GR3 table 1); the NO REWIND form closes the file, which
      *> is then opened and read again (a removed reel/unit "may be
      *> accessed again ... if a CLOSE statement without the REEL or
      *> UNIT phrase is subsequently executed", GR3 D). Each shows only
      *> its status class, 0: the status is 07 on a non-reel/unit
      *> medium and 00 on a reel/unit one, and which medium the ASSIGN
      *> literal names is the implementor's (§1985:VII.2.3.4 GR3).
      *> kb/Work PB6897: the test claims row GR3 (table 1), whose outcomes it shows, and not row GR2: GR2 only defines the
      *> three file categories, and the one output that told a category apart, the 07, is now hidden behind the status
      *> class. Every outcome left holds for every category, so no portable program shows which category a file is in.
      *> Sibling of the withdrawn pb141_close_forms
      *> (kb/Work PB6880, PB6883, PB6888), with no critical I-O
      *> status: every I-O statement it runs is successful or an
      *> at end condition, so nothing is left to the implementor
      *> action after a critical status (§1985:VII.1.3.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB141CFU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb141cf.dat"
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT S
           MOVE "DATA0001" TO S-REC
           WRITE S-REC
           CLOSE S REEL
           DISPLAY "REEL=" WS-ST (1:1)
           CLOSE S UNIT FOR REMOVAL
           DISPLAY "UNITR=" WS-ST (1:1)
           CLOSE S WITH NO REWIND
           DISPLAY "NOREW=" WS-ST (1:1)
           OPEN INPUT S
           DISPLAY "REOPEN=" WS-ST
           READ S AT END CONTINUE END-READ
           DISPLAY "READ=" WS-ST " REC=" S-REC
           CLOSE S
           STOP RUN.
