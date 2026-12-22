      *>--- conformance-case
      *> id: w85_pb7024_pin_record_delimiter
      *> rules: [1985-SR-VII.2.8.3-1, 1985-SR-VII.2.8.3-2,
      *>    1985-GR-VII.2.8.4-6, 2014-FMT-12.4.4.1]
      *> accept: [85, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7024: NOT PORTABLE. The rows are implementor-only:
      *> every RECORD DELIMITER clause names STANDARD-1 or an
      *> implementor-name, and "the method used for determining the
      *> length of a variable length record is that associated with
      *> implementor-name-1 by the implementor" (§1985:VII.2.8.4 GR3);
      *> "If the STANDARD-1 phrase is specified, the external medium
      *> must be a magnetic tape file" (§1985:VII.2.8.3 SR2), a reel
      *> device an implementation need not provide: "Language elements
      *> that pertain to specific hardware components for which support
      *> is not claimed need not be implemented" (§1985:I.1.5.2.5.1).
      *> This test pins WiseOwl's own choice (docs/CONFORMANCE.md
      *> DOC-A.1-150 and section 2 row 26).
      *>   SR1: the clause on variable-length files, "The RECORD
      *>   DELIMITER clause may be specified only for variable length
      *>   records." (§1985:VII.2.8.3 SR1), with each implementor-name
      *>   WiseOwl provides: LINE-SEQUENTIAL (each record ended by the
      *>   host line delimiter) and BINARY-SEQUENTIAL (each record
      *>   framed by a 4-byte little-endian length prefix). Each file is
      *>   written and read back with its record lengths: LS-1, LS-2,
      *>   BS-1.
      *>   SR2: STANDARD-1 is accepted with the warning COBOL1778 and
      *>   has no effect: the file keeps the BINARY-SEQUENTIAL method.
      *>   Read back through a fixed 7-character description, each file
      *>   of one 3-character record XYZ shows the prefix bytes 3 0 0 0
      *>   (ordinals 4 1 1 1) and then XYZ: BS-BYTES and S1-BYTES.
      *>   GR6: the external file XF is described in this program and in
      *>   the program it contains with the same RECORD DELIMITER
      *>   specification (LINE-SEQUENTIAL), so the run unit is legal;
      *>   this program writes AB and the contained one reads it: XF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PRDL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF ASSIGN TO "w85prdl1.dat"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS L-ST.
           SELECT BF ASSIGN TO "w85prdl2.dat"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS BINARY-SEQUENTIAL
               FILE STATUS IS B-ST.
           SELECT BX ASSIGN TO "w85prdl2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS X-ST.
           SELECT TF ASSIGN TO "w85prdl3.dat"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS STANDARD-1
               FILE STATUS IS T-ST.
           SELECT TX ASSIGN TO "w85prdl3.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS X-ST.
           SELECT XF ASSIGN TO "w85prdl4.dat"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS XF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  LF
           RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
               DEPENDING ON L-LEN.
       01  L-REC PIC X(8).
       FD  BF
           RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
               DEPENDING ON B-LEN.
       01  B-REC PIC X(8).
       FD  BX.
       01  BX-REC.
           05  BX-B PIC X OCCURS 4 TIMES.
           05  BX-T PIC X(3).
       FD  TF
           RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
               DEPENDING ON T-LEN.
       01  T-REC PIC X(8).
       FD  TX.
       01  TX-REC.
           05  TX-B PIC X OCCURS 4 TIMES.
           05  TX-T PIC X(3).
       FD  XF IS EXTERNAL
           RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
               DEPENDING ON XF-LEN.
       01  XF-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  L-ST   PIC XX.
       01  B-ST   PIC XX.
       01  T-ST   PIC XX.
       01  X-ST   PIC XX.
       01  XF-ST  PIC XX.
       01  L-LEN  PIC 99.
       01  B-LEN  PIC 99.
       01  T-LEN  PIC 99.
       01  XF-LEN PIC 99 EXTERNAL.
       01  I      PIC 9.
       01  E      PIC Z9.
       01  OE     PIC 9.
       01  OS     PIC X(7).
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT LF.
           MOVE 3 TO L-LEN. MOVE "ABC" TO L-REC. WRITE L-REC.
           MOVE 5 TO L-LEN. MOVE "DEFGH" TO L-REC. WRITE L-REC.
           CLOSE LF.
           OPEN INPUT LF.
           READ LF AT END DISPLAY "LS-1 EOF" END-READ.
           MOVE L-LEN TO E.
           DISPLAY "LS-1 " L-ST " " E " " L-REC.
           READ LF AT END DISPLAY "LS-2 EOF" END-READ.
           MOVE L-LEN TO E.
           DISPLAY "LS-2 " L-ST " " E " " L-REC.
           CLOSE LF.
           OPEN OUTPUT BF.
           MOVE 3 TO B-LEN. MOVE "XYZ" TO B-REC. WRITE B-REC.
           CLOSE BF.
           OPEN INPUT BF.
           READ BF AT END DISPLAY "BS-1 EOF" END-READ.
           MOVE B-LEN TO E.
           DISPLAY "BS-1 " B-ST " " E " " B-REC.
           CLOSE BF.
           OPEN INPUT BX.
           READ BX AT END DISPLAY "BS-BYTES EOF" END-READ.
           MOVE SPACES TO OS.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               COMPUTE OE = FUNCTION ORD (BX-B (I))
               MOVE OE TO OS (I * 2 - 1:1)
           END-PERFORM.
           DISPLAY "BS-BYTES " X-ST " " OS " " BX-T.
           CLOSE BX.
           OPEN OUTPUT TF.
           MOVE 3 TO T-LEN. MOVE "XYZ" TO T-REC. WRITE T-REC.
           CLOSE TF.
           OPEN INPUT TX.
           READ TX AT END DISPLAY "S1-BYTES EOF" END-READ.
           MOVE SPACES TO OS.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               COMPUTE OE = FUNCTION ORD (TX-B (I))
               MOVE OE TO OS (I * 2 - 1:1)
           END-PERFORM.
           DISPLAY "S1-BYTES " X-ST " " OS " " TX-T.
           CLOSE TX.
           OPEN OUTPUT XF.
           MOVE 2 TO XF-LEN. MOVE "AB" TO XF-REC. WRITE XF-REC.
           CLOSE XF.
           CALL "W85PRDLX".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PRDLX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "w85prdl4.dat"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS XF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
               DEPENDING ON XF-LEN.
       01  XF-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  XF-ST  PIC XX.
       01  XF-LEN PIC 99 EXTERNAL.
       01  E      PIC Z9.
       PROCEDURE DIVISION.
       Q0.
           OPEN INPUT XF.
           READ XF AT END DISPLAY "XF EOF" END-READ.
           MOVE XF-LEN TO E.
           DISPLAY "XF " XF-ST " " E " " XF-REC.
           CLOSE XF.
           EXIT PROGRAM.
       END PROGRAM W85PRDLX.
       END PROGRAM W85PRDL.
