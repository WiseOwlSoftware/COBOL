      *>--- conformance-case
      *> id: pb7522-file-status-cell-subscript-2002
      *> rules: [2002-GR-12.3.4.7.3-1, 2002-GR-8.4.1.2.3-1,
      *>    2002-GR-14.5.4-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - the FILE STATUS operand FS (I) is subscripted
      *> by an item of a record passed BY REFERENCE: W, which holds I,
      *> is the argument of a CALL whose program stores into I. The
      *> subscript is still read each time an input-output statement
      *> stores the status (§2002:12.3.4.7.3 GR1, §2002:14.5.4 p2), so
      *> it is the value the called program left there.
      *> cite.py: OK  §2002:12.3.4.7.3 GR1, §2002:14.5.4 p2
      *>
      *> Derived. FS-TAB is set to dashes. OPEN OUTPUT with I = 1 stores
      *> "00" (§2002:9.1.12.1) in FS (1), WRITE with I = 2 in FS (2):
      *> W 0000. With FS-TAB reset, the called program stores 1 into its
      *> linkage item, which is I, and CLOSE stores "00" in FS (1):
      *> C 00--.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522FC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb7522-file-status-cell.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS (I).
       DATA DIVISION.
       FILE SECTION.
       FD  SQF.
       01  SQ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS-TAB.
           05  FS PIC XX OCCURS 2 TIMES.
       01  W.
           05  I  PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "-" TO FS-TAB
           OPEN OUTPUT SQF
           MOVE 2 TO I
           MOVE "AAAA" TO SQ-REC
           WRITE SQ-REC
           DISPLAY "W " FS-TAB
           MOVE ALL "-" TO FS-TAB
           CALL "PB7522FD" USING W
           CLOSE SQF
           DISPLAY "C " FS-TAB
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522FD.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L.
           05  LI PIC 9.
       PROCEDURE DIVISION USING L.
           MOVE 1 TO LI
           GOBACK.
       END PROGRAM PB7522FD.
       END PROGRAM PB7522FC.
