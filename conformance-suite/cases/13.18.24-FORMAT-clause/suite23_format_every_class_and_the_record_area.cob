      *>--- conformance-case
      *> id: suite23_format_every_class_and_the_record_area
      *> rules: [GR-13.18.24.4-4, GR-13.18.24.4-6, GR-13.18.24.4-8,
      *>    2014-GR-13.18.24.3-4, 2014-GR-13.18.24.3-6,
      *>    2014-GR-13.18.24.3-8, 2014-GR-9.1.1-p6]
      *> accept: {from: 2014}
      *> requires: [A.3-15, A.3-16, A.3-22, A.3-23, A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.24.4 GR4 lists the items CHARACTER selects:
      *> alphabetic, alphanumeric, boolean of usage display, national,
      *> and numeric of usage display and national. GR6: NUMERIC
      *> selects the numeric items of the other usages. What stands on
      *> the medium is the implementor's (GR10); an item selected is
      *> "restored to the same internal representation when read with
      *> the same FORMAT clause" (GR11), and by GR8 "Output formatting
      *> does not appear in the record area". Each file shares its
      *> record area with another, so after each WRITE the area still
      *> holds the record and is compared; then it is filled anew,
      *> each file is read and the record is compared again.
      *> Fails if an item of a class of the list comes back changed, a
      *> negative value loses its sign, or the WRITE leaves the
      *> formatted text in the record area.
      *> §2014:13.18.24.3 GR4, GR6, GR8, GR10 and GR11 are the same
      *> rules in the same words. §2014:9.1.1: "any translation
      *> required by the presence of a CODE-SET or FORMAT clause is
      *> accomplished" when a record goes to or from a physical unit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23FMTC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s23fmtc.dat" ORGANIZATION SEQUENTIAL.
           SELECT N ASSIGN TO "s23fmtn.dat" ORGANIZATION SEQUENTIAL.
           SELECT FH ASSIGN TO "s23fmth.dat" ORGANIZATION SEQUENTIAL.
           SELECT NH ASSIGN TO "s23fmti.dat" ORGANIZATION SEQUENTIAL.
       I-O-CONTROL.
           SAME RECORD AREA FOR F FH
           SAME RECORD AREA FOR N NH.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           FORMAT CHARACTER DATA.
       01  F-REC.
           05  F-ALPHA PIC A(3).
           05  F-ALNUM PIC X(3).
           05  F-BOOL  PIC 1(4).
           05  F-NAT   PIC N(2).
           05  F-NEG   PIC S9(3).
           05  F-POS   PIC S9(3).
           05  F-NNUM  PIC S9(3) USAGE NATIONAL.
       FD  FH.
       01  FH-REC PIC X.
       FD  N RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           FORMAT NUMERIC DATA.
       01  N-REC.
           05  N-BIN   PIC S9(4) BINARY.
           05  N-PACK  PIC S9(5)V99 PACKED-DECIMAL.
           05  N-COMP  PIC 9(4) COMP.
           05  N-LONG  USAGE BINARY-LONG.
           05  N-FLOAT USAGE FLOAT-LONG.
       FD  NH.
       01  NH-REC PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F FH N NH.
           MOVE "ABC" TO F-ALPHA.
           MOVE "X1-" TO F-ALNUM.
           MOVE B"1010" TO F-BOOL.
           MOVE N"no" TO F-NAT.
           MOVE -12 TO F-NEG.
           MOVE 34 TO F-POS.
           MOVE -56 TO F-NNUM.
           WRITE F-REC.
           DISPLAY "AREA AFTER WRITE" WITH NO ADVANCING.
           PERFORM CHECK-F.
           MOVE -300 TO N-BIN.
           MOVE -1234.56 TO N-PACK.
           MOVE 9999 TO N-COMP.
           MOVE -70000 TO N-LONG.
           MOVE -1.5 TO N-FLOAT.
           WRITE N-REC.
           DISPLAY "AREA AFTER WRITE" WITH NO ADVANCING.
           PERFORM CHECK-N.
           CLOSE F FH N NH.
           INITIALIZE F-REC N-REC.
           OPEN INPUT F N.
           READ F AT END DISPLAY "NO RECORD" END-READ.
           DISPLAY "RECORD READ" WITH NO ADVANCING.
           PERFORM CHECK-F.
           READ N AT END DISPLAY "NO RECORD" END-READ.
           DISPLAY "RECORD READ" WITH NO ADVANCING.
           PERFORM CHECK-N.
           CLOSE F N.
           STOP RUN.
       CHECK-F.
           IF F-ALPHA = "ABC" AND F-ALNUM = "X1-"
                   AND F-BOOL = B"1010" AND F-NAT = N"no"
                   AND F-NEG = -12 AND F-POS = 34 AND F-NNUM = -56
               DISPLAY " CHARACTER SAME"
           ELSE
               DISPLAY " CHARACTER CHANGED"
           END-IF.
       CHECK-N.
           IF N-BIN = -300 AND N-PACK = -1234.56 AND N-COMP = 9999
                   AND N-LONG = -70000 AND N-FLOAT = -1.5
               DISPLAY " NUMERIC SAME"
           ELSE
               DISPLAY " NUMERIC CHANGED"
           END-IF.
