      *>--- conformance-case
      *> id: 2014-DOC-A_1-94
      *> rules: [2014-DOC-A.1-94]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:9.1.12 leaves to the implementor what happens after a fatal
      *> I-O status. The determination (A.1 item 103 of 2023, shared by
      *> 2014-DOC-A.1-94): with a FILE STATUS clause or an applicable USE
      *> procedure the run unit continues; with neither it ends.
      *> 35, 48 and 38 are fatal (first digit 3 or 4). A compiler that
      *> stopped on G, L or H would lose a line; one that went on after F
      *> would print the last DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A194.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "d14a194g" FILE STATUS IS FS.
           SELECT L ASSIGN TO "d14a194l" FILE STATUS IS LS.
           SELECT H ASSIGN TO "d14a194h".
           SELECT F ASSIGN TO "d14a194f".
       DATA DIVISION.
       FILE SECTION.
       FD G.
       01 G-REC PIC X.
       FD L.
       01 L-REC PIC X.
       FD H.
       01 H-REC PIC X.
       FD F.
       01 F-REC PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 LS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-H SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON H.
       D-P.
           DISPLAY "USE H".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN INPUT G.
           DISPLAY "STATUS " FS.
           MOVE "X" TO G-REC.
           WRITE G-REC.
           DISPLAY "STATUS " FS.
           OPEN OUTPUT L.
           CLOSE L WITH LOCK.
           OPEN INPUT L.
           DISPLAY "STATUS " LS.
           OPEN INPUT H.
           DISPLAY "AFTER H".
           OPEN INPUT F.
           DISPLAY "AFTER F, NOT REACHED".
           STOP RUN.
