      *>--- conformance-case
      *> id: g85_bf24_06-use-85
      *> rules: [1985-GR-VII.4.3.4-3, 2014-GR-14.9.26.3-6]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.3.4 GR3: "except for a MERGE statement with the
      *> USING or GIVING phrase, an OPEN statement, or a SORT
      *> statement with the USING or GIVING phrase"
      *> SORT and MERGE with USING and GIVING reference files that
      *> are not open and open and close them themselves; an ordinary
      *> WRITE to a closed file ends 48 in the USE procedure.
      *> Sibling of the withdrawn g85_bf24_06 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2406U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85bf2406f.dat"
               FILE STATUS IS ST-F.
           SELECT G ASSIGN TO "g85bf2406g.dat"
               FILE STATUS IS ST-G.
           SELECT H ASSIGN TO "g85bf2406h.dat"
               FILE STATUS IS ST-H.
           SELECT SW ASSIGN TO "g85bf2406w.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       FD  G.
       01  G-REC PIC X(4).
       FD  H.
       01  H-REC PIC X(4).
       SD  SW.
       01  SW-REC.
           05 SW-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-F PIC XX.
       01  ST-G PIC XX.
       01  ST-H PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       F-ERR-PARA.
           DISPLAY "USE-F=" ST-F.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           DISPLAY "OPEN-F=" ST-F.
           MOVE "C003" TO F-REC.
           WRITE F-REC.
           MOVE "A001" TO F-REC.
           WRITE F-REC.
           MOVE "B002" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN OUTPUT H.
           MOVE "A000" TO H-REC.
           WRITE H-REC.
           MOVE "B005" TO H-REC.
           WRITE H-REC.
           CLOSE H.
           SORT SW ON ASCENDING KEY SW-KEY USING F GIVING G.
           OPEN INPUT F.
           DISPLAY "OPEN-F2=" ST-F.
           CLOSE F.
           OPEN INPUT G.
           DISPLAY "OPEN-G=" ST-G.
           READ G AT END DISPLAY "G-EOF-EARLY".
           DISPLAY "G1=" G-REC.
           READ G AT END DISPLAY "G-EOF-EARLY".
           DISPLAY "G2=" G-REC.
           READ G AT END DISPLAY "G-EOF-EARLY".
           DISPLAY "G3=" G-REC.
           CLOSE G.
           MERGE SW ON ASCENDING KEY SW-KEY USING G H GIVING F.
           OPEN INPUT F.
           DISPLAY "OPEN-F3=" ST-F.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F1=" F-REC.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F2=" F-REC.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F3=" F-REC.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F4=" F-REC.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F5=" F-REC.
           READ F AT END DISPLAY "F-EOF".
           CLOSE F.
           WRITE F-REC.
           STOP RUN.
