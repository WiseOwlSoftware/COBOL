*>--- conformance-case
*> id: suite14_display_of_national_of
*> rules: [GR-15.2-3, AR-15.3-9, RV-15.26.4-1, RV-15.26.4-4,
*>    RV-15.66.4-1, RV-15.66.4-4, FMT-15.26.2, 2002-FMT-15.21.1,
*>    2002-RV-15.53.3-1, 2002-RV-15.53.3-4, 2014-DOC-A.3-32,
*>    2014-GR-8.3.1.2.4.3-3, 2014-GR-15.2-1, 2014-GR-15.2-3,
*>    2014-AR-15.3-8, 2014-RV-15.61.3-1, 2014-RV-15.61.3-4,
*>    2002-GR-15.1-1, 2002-GR-15.1-3]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> FUNCTION DISPLAY-OF and FUNCTION NATIONAL-OF (§2014:15.21,
      *> 15.61). Every character converted is a basic letter, which has a
      *> corresponding character in both character sets, so argument-2 of
      *> DISPLAY-OF has nothing to replace.
      *> The lengths are the numbers of characters converted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DNOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-SRC    PIC N(5) VALUE N"HELLO".
       01 N-WIDE   PIC N(3).
       01 N-DEST   PIC N(4).
       01 N-CMP    PIC N(2).
       01 A-SRC    PIC X(3) VALUE "XYZ".
       01 A-DEST   PIC X(6).
       01 LEN-R    PIC 9(2).
       01  LEN-R-E PIC Z9.
       01  N-DEST-E PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION DISPLAY-OF(N-SRC) TO A-DEST.
           DISPLAY "DOF=" A-DEST.
           MOVE FUNCTION NATIONAL-OF(A-SRC) TO N-DEST.
           IF N-DEST = N"XYZ"
               MOVE "XYZ" TO N-DEST-E
           ELSE
               MOVE ALL "?" TO N-DEST-E
           END-IF
           DISPLAY "NOF=" N-DEST-E.
           MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF("AB")) TO A-DEST.
           DISPLAY "RT=" A-DEST.
           MOVE FUNCTION NATIONAL-OF("AB") TO N-CMP.
           IF N-CMP = N"AB" THEN DISPLAY "EQ=YES" ELSE DISPLAY "EQ=NO".
           MOVE N"AQB" TO N-WIDE.
           MOVE FUNCTION DISPLAY-OF(N-WIDE) TO A-DEST.
           DISPLAY "SUB1=" A-DEST.
           MOVE FUNCTION DISPLAY-OF(N-WIDE, "#") TO A-DEST.
           DISPLAY "SUB2=" A-DEST.
           MOVE FUNCTION LENGTH(FUNCTION DISPLAY-OF(N-SRC)) TO LEN-R.
           MOVE LEN-R TO LEN-R-E
           DISPLAY "LEN-D=" LEN-R-E.
           MOVE FUNCTION LENGTH(FUNCTION NATIONAL-OF(A-SRC)) TO LEN-R.
           MOVE LEN-R TO LEN-R-E
           DISPLAY "LEN-N=" LEN-R-E.
           STOP RUN.
