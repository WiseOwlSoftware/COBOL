      *>--- conformance-case
      *> id: pb7510-file-status-subscript-global-2002
      *> rules: [2002-GR-12.3.4.7.3-1, 2002-SR-12.3.4.7.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7510 - a contained program's input-output statement
      *> on a GLOBAL file stores the I-O status into the element of the
      *> container's FILE STATUS table that the subscript names when the
      *> statement executes, though neither the table nor the subscript
      *> is a global name. §2002:12.3.4.7.3 GR1's NOTE: "In the case
      *> where a file-name is global and data-name-1 is not, data-name-1
      *> is updated by references to file-name in contained programs
      *> even though data-name-1 is a local name." The subscript is
      *> written on the clause, so the clause's item is FS (I) at
      *> whatever statement updates it (§2002:5.1.3, §2002:14.5.4 p2).
      *> cite.py: OK  §2002:12.3.4.7.3 GR1, §2002:14.5.4 p2
      *>
      *> Derived. OPEN OUTPUT with I = 1 stores "00" in FS (1); the
      *> contained program's WRITE, with I = 3, stores "00" in FS (3);
      *> CLOSE with I = 2 stores "00" in FS (2); FS (4) keeps its
      *> dashes: 000000--.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7510GO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb7510-file-status-global.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS (I).
       DATA DIVISION.
       FILE SECTION.
       FD  SQF IS GLOBAL.
       01  SQ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS-TAB.
           05  FS PIC XX OCCURS 4 TIMES.
       01  I  PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           MOVE ALL "-" TO FS-TAB
           OPEN OUTPUT SQF
           MOVE 3 TO I
           CALL "PB7510GI"
           MOVE 2 TO I
           CLOSE SQF
           DISPLAY FS-TAB
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7510GI.
       PROCEDURE DIVISION.
           MOVE "ABCD" TO SQ-REC
           WRITE SQ-REC
           GOBACK.
       END PROGRAM PB7510GI.
       END PROGRAM PB7510GO.
