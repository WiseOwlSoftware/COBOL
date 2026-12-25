      *>--- conformance-case
      *> id: 2002-GR-14_8_36_3-6-3
      *> rules: [2002-GR-14.8.36.3-6, 2002-GR-14.8.36.3-15,
      *>    2014-GR-14.9.36.3-7, GR-14.9.40.4-7, 2014-GR-14.9.36.3-16,
      *>    GR-14.9.40.4-16]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.36.3 GR6 a) and GR15 a): the one record
      *> description is "an elementary data item of usage national
      *> and of category numeric, numeric-edited, or boolean", so
      *> "the record is filled with national space characters." The
      *> USING records hold two national characters, " 7", "10" or
      *> "42". They are released to a sort file with records of four
      *> and, by a second statement, returned from one with records
      *> of two to a GIVING file with records of four of the same
      *> category, which the program reads as four national
      *> characters. The last two are looked at one by one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS N"D" N"C" N"B" N"A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT UE ASSIGN TO "srtelemue.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT GE ASSIGN TO "srtelemge.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RE ASSIGN TO "srtelemge.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT UB ASSIGN TO "srtelemub.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT GB ASSIGN TO "srtelemgb.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RB ASSIGN TO "srtelemgb.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT UN ASSIGN TO "srtelemun.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT GN ASSIGN TO "srtelemgn.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RN ASSIGN TO "srtelemgn.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SL ASSIGN TO "srteleml.srt".
           SELECT SS ASSIGN TO "srtelems.srt".
       DATA DIVISION.
       FILE SECTION.
       FD UE.
       01 UE-R PIC Z9 USAGE NATIONAL.
       FD GE.
       01 GE-R PIC ZZZ9 USAGE NATIONAL.
       FD RE.
       01 RE-R PIC N(4).
       FD UB.
       01 UB-R PIC 1(2) USAGE NATIONAL.
       FD GB.
       01 GB-R PIC 1(4) USAGE NATIONAL.
       FD RB.
       01 RB-R PIC N(4).
       FD UN.
       01 UN-R PIC 9(2) USAGE NATIONAL.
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
           DISPLAY "NUMERIC-EDITED"
           SORT SL ON ASCENDING KEY SL-R
               USING UE
               OUTPUT PROCEDURE IS SHOW-RELEASED
           SORT SS ON ASCENDING KEY SS-R
               USING UE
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
           DISPLAY "BOOLEAN"
           SORT SL ON ASCENDING KEY SL-R
               USING UB
               OUTPUT PROCEDURE IS SHOW-RELEASED
           SORT SS ON ASCENDING KEY SS-R
               USING UB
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
           DISPLAY "NUMERIC"
           SORT SL ON ASCENDING KEY SL-R
               USING UN
               OUTPUT PROCEDURE IS SHOW-RELEASED
           SORT SS ON ASCENDING KEY SS-R
               USING UN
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
