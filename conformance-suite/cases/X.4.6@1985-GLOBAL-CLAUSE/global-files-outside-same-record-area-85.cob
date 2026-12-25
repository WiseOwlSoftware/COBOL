      *>--- conformance-case
      *> id: global-files-outside-same-record-area-85
      *> rules: [1985-SR-X.4.6.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.4.6.3 SR3: "If the SAME RECORD AREA clause is specified
      *> for several files, the record description entries or the file
      *> description entries for these files must not include the GLOBAL
      *> clause." The rule is about the files of that clause. G1 is
      *> global and a SAME AREA clause, without RECORD, names it; G2 is
      *> global and no SAME clause names it. Both are legal beside the
      *> SAME RECORD AREA clause of F1 and F2.
      *> F1 and F2 share one record area, so the value moved to F1-REC
      *> is the content of F2-REC. The contained program writes a record
      *> to G1 and one to G2, by their global names, and this program
      *> reads them back.
      *> Fails if a program with a SAME RECORD AREA clause may have no
      *> global file at all, or if any SAME clause excludes GLOBAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M6GSRA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "m6gsra1.dat".
           SELECT F2 ASSIGN TO "m6gsra2.dat".
           SELECT G1 ASSIGN TO "m6gsra3.dat".
           SELECT G2 ASSIGN TO "m6gsra4.dat".
           SELECT H ASSIGN TO "m6gsra5.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2
           SAME AREA FOR G1 H.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(6).
       FD  F2.
       01  F2-REC PIC X(6).
       FD  G1 IS GLOBAL.
       01  G1-REC PIC X(6).
       FD  G2 IS GLOBAL.
       01  G2-REC PIC X(6).
       FD  H.
       01  H-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           MOVE "SHARED" TO F1-REC.
           DISPLAY "F2-REC " F2-REC.
           CLOSE F1 F2.
           CALL "M6GSRB".
           OPEN INPUT G1 G2.
           READ G1 AT END DISPLAY "G1 IS EMPTY".
           DISPLAY "G1 " G1-REC.
           READ G2 AT END DISPLAY "G2 IS EMPTY".
           DISPLAY "G2 " G2-REC.
           CLOSE G1 G2.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M6GSRB.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT G1 G2.
           MOVE "FIRST1" TO G1-REC.
           WRITE G1-REC.
           MOVE "OTHER2" TO G2-REC.
           WRITE G2-REC.
           CLOSE G1 G2.
       LAST-P.
           EXIT PROGRAM.
       END PROGRAM M6GSRB.
       END PROGRAM M6GSRA.
