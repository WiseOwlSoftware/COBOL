*>--- conformance-case
*> id: pb7701_strong_type_aligned
*> rules: [SR-14.8.2.2-1, 2014-GR-8.5.3-p6]
*> accept: [2002, 2014]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7701. Two type declarations of different source elements are one type when they are equivalent, and equivalent
      *> elementary items have the same clauses of a list that has no ALIGNED before COBOL-2023 (§2002:8.5.3; §2014:8.5.3;
      *> §2023:8.5.3.1 names it). The two BT differ in ALIGNED alone, at a position that is a byte boundary with and without it.
      *> So the argument and the formal parameter are of the same type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7701SP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BT TYPEDEF STRONG.
          05 B1 PIC 1(8) USAGE BIT.
          05 X1 PIC X.
       01 M TYPE BT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE B"10100000" TO B1 OF M
           MOVE "k" TO X1 OF M
           CALL "PB7701TP" AS NESTED USING M
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7701TP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BT TYPEDEF STRONG.
          05 B1 PIC 1(8) USAGE BIT ALIGNED.
          05 X1 PIC X.
       LINKAGE SECTION.
       01 L TYPE BT.
       PROCEDURE DIVISION USING L.
           DISPLAY B1 OF L X1 OF L
           GOBACK.
       END PROGRAM PB7701TP.
       END PROGRAM PB7701SP.
