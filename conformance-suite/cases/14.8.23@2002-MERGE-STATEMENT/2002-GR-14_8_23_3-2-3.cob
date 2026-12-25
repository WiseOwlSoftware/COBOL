      *>--- conformance-case
      *> id: 2002-GR-14_8_23_3-2-3
      *> rules: [2002-GR-14.8.23.3-2, 2002-GR-14.8.23.3-13,
      *>    2014-GR-14.9.23.3-2, GR-14.9.24.4-2, 2014-SR-13.18.60.2-12,
      *>    SR-13.18.60.3-12, 2014-GR-14.9.23.3-13, GR-14.9.24.4-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.23.3 GR2 a) and GR13 a): the one record
      *> description is "an elementary data item of usage national
      *> and of category numeric, numeric-edited, or boolean", so
      *> "the record is filled with national space characters." The
      *> USING records hold two national characters, " 7", "10" or
      *> "42". They are released to a sort file with records of four
      *> and, by a second statement, returned from one with records
      *> of two to a GIVING file with records of four of the same
      *> category, which the program reads as four national
      *> characters. The last two are looked at one by one. The
      *> second USING file of each MERGE is empty.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS N"D" N"C" N"B" N"A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT UE ASSIGN TO "mrgelemue.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT VE ASSIGN TO "mrgelemve.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT GE ASSIGN TO "mrgelemge.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RE ASSIGN TO "mrgelemge.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT UB ASSIGN TO "mrgelemub.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT VB ASSIGN TO "mrgelemvb.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT GB ASSIGN TO "mrgelemgb.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RB ASSIGN TO "mrgelemgb.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT UN ASSIGN TO "mrgelemun.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT VN ASSIGN TO "mrgelemvn.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT GN ASSIGN TO "mrgelemgn.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RN ASSIGN TO "mrgelemgn.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SL ASSIGN TO "mrgeleml.srt".
           SELECT SS ASSIGN TO "mrgelems.srt".
       DATA DIVISION.
       FILE SECTION.
       FD UE.
       01 UE-R PIC Z9 USAGE NATIONAL.
       FD VE.
       01 VE-R PIC Z9 USAGE NATIONAL.
       FD GE.
       01 GE-R PIC ZZZ9 USAGE NATIONAL.
       FD RE.
       01 RE-R PIC N(4).
       FD UB.
       01 UB-R PIC 1(2) USAGE NATIONAL.
       FD VB.
       01 VB-R PIC 1(2) USAGE NATIONAL.
       FD GB.
       01 GB-R PIC 1(4) USAGE NATIONAL.
       FD RB.
       01 RB-R PIC N(4).
       FD UN.
       01 UN-R PIC 9(2) USAGE NATIONAL.
       FD VN.
       01 VN-R PIC 9(2) USAGE NATIONAL.
       FD GN.
       01 GN-R PIC 9(4) USAGE NATIONAL.
       FD RN.
       01 RN-R PIC N(4).
       SD SL.
       01 SL-R PIC N(4).
       SD SS.
       01 SS-R PIC N(2).
       WORKING-STORAGE SECTION.
       01 R PIC N(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT UE
           MOVE 7 TO UE-R
           WRITE UE-R
           CLOSE UE
           OPEN OUTPUT VE
           CLOSE VE
           DISPLAY "NUMERIC-EDITED"
           MERGE SL ON ASCENDING KEY SL-R
               USING UE VE
               OUTPUT PROCEDURE IS SHOW-RELEASED
           MERGE SS ON ASCENDING KEY SS-R
               USING UE VE
               GIVING GE
           OPEN INPUT RE
           READ RE
               AT END DISPLAY "NO RECORD"
               NOT AT END
                   MOVE RE-R TO R
                   DISPLAY "RETURNED"
                   PERFORM SHOW-R
           END-READ
           CLOSE RE
           OPEN OUTPUT UB
           MOVE B"10" TO UB-R
           WRITE UB-R
           CLOSE UB
           OPEN OUTPUT VB
           CLOSE VB
           DISPLAY "BOOLEAN"
           MERGE SL ON ASCENDING KEY SL-R
               USING UB VB
               OUTPUT PROCEDURE IS SHOW-RELEASED
           MERGE SS ON ASCENDING KEY SS-R
               USING UB VB
               GIVING GB
           OPEN INPUT RB
           READ RB
               AT END DISPLAY "NO RECORD"
               NOT AT END
                   MOVE RB-R TO R
                   DISPLAY "RETURNED"
                   PERFORM SHOW-R
           END-READ
           CLOSE RB
           OPEN OUTPUT UN
           MOVE 42 TO UN-R
           WRITE UN-R
           CLOSE UN
           OPEN OUTPUT VN
           CLOSE VN
           DISPLAY "NUMERIC"
           MERGE SL ON ASCENDING KEY SL-R
               USING UN VN
               OUTPUT PROCEDURE IS SHOW-RELEASED
           MERGE SS ON ASCENDING KEY SS-R
               USING UN VN
               GIVING GN
           OPEN INPUT RN
           READ RN
               AT END DISPLAY "NO RECORD"
               NOT AT END
                   MOVE RN-R TO R
                   DISPLAY "RETURNED"
                   PERFORM SHOW-R
           END-READ
           CLOSE RN
           STOP RUN.
       SHOW-RELEASED.
           RETURN SL
               AT END DISPLAY "NO RECORD"
               NOT AT END
                   MOVE SL-R TO R
                   DISPLAY "RELEASED"
                   PERFORM SHOW-R
           END-RETURN.
       SHOW-R.
           IF (R (1:2) = N" 7" OR N"10" OR N"42")
              AND R (3:1) = N" " AND R (4:1) = N" "
               DISPLAY "  VALUE AND NATIONAL SPACES"
           ELSE
               DISPLAY "  WRONG FILL"
           END-IF.
