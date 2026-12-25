      *>--- conformance-case
      *> id: 2014-GR-14_9_5_3-9
      *> rules: [2014-GR-14.9.5.3-9, 2014-GR-14.6.2.1.2.2-p1,
      *>    GR-14.9.5.4-9, 2002-GR-14.8.5.3-9, GR-9.1.4-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.5.3 GR9 (§2023:14.9.5.4 GR9): the CANCEL closes each
      *> open file "associated with an internal file connector". F1 and
      *> F2 are closed, so the next call opens them (status 00, not 41).
      *> The file connector of FX is external: FX stays open, so the
      *> next call writes its second record without an OPEN (status 00;
      *> on a closed file the WRITE would give 48), and both records
      *> are read back. The file status of an external file is an
      *> external data item (§2023:14.8.4.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R50CL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M PIC X VALUE "1".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "R50CLS" USING M
           CANCEL "R50CLS"
           MOVE "2" TO M
           CALL "R50CLS" USING M
           STOP RUN.
       END PROGRAM R50CL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R50CLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "r50f1.dat" FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "r50f2.dat" FILE STATUS IS S2.
           SELECT FX ASSIGN TO "r50fx.dat" FILE STATUS IS SX.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD FX IS EXTERNAL.
       01 RX PIC X(4).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       01 SX PIC XX IS EXTERNAL.
       LINKAGE SECTION.
       01 LK PIC X.
       PROCEDURE DIVISION USING LK.
       SUB-P.
           IF LK = "1"
               OPEN OUTPUT F1
               OPEN OUTPUT F2
               OPEN OUTPUT FX
               DISPLAY "OPEN " S1 " " S2 " " SX
               MOVE "XXX1" TO RX
               WRITE RX
           ELSE
               OPEN INPUT F1
               OPEN INPUT F2
               DISPLAY "AGAIN " S1 " " S2
               MOVE "NO" TO SX
               MOVE "XXX2" TO RX
               WRITE RX
               DISPLAY "EXTERNAL WRITE " SX
               CLOSE F1 F2 FX
               OPEN INPUT FX
               READ FX
               DISPLAY RX
               READ FX
               DISPLAY RX
               CLOSE FX
           END-IF
           GOBACK.
       END PROGRAM R50CLS.
