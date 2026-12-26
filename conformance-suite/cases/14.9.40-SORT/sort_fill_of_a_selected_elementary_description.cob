      *>--- conformance-case
      *> id: sort_fill_of_a_selected_elementary_description
      *> rules: [GR-14.9.40.4-7, 2014-GR-14.9.36.3-7,
      *>    2002-GR-14.8.36.3-6]
      *> accept: {from: 2002}
      *> requires: [A.3-27, A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.4 GR7b (§2014:14.9.36.3 GR7b, §2002:14.8.36.3
      *> GR6b): with several record descriptions "the rules of the
      *> SELECT WHEN clause are applied to the record to select its
      *> description. When the record is described as a national data
      *> item or as an elementary data item of usage national and of
      *> category numeric, numeric-edited, or boolean, the record is
      *> filled with national space characters."
      *> F9, FE and FB have a CODE-SET clause, so SELECT WHEN is
      *> evaluated (§2002:13.16.49.3 GR1). Their first description is
      *> an elementary item of usage national, numeric in F9,
      *> numeric-edited in FE and boolean in FB; the other one is a
      *> group that is not national. The record of each file is
      *> selected as the elementary item. It has four national
      *> characters and the record of the sort file has eight; the last
      *> four are looked at one by one. 2002-GR-14_8_36_3-6-2 shows a
      *> record of the other description.
      *> Fails if a selected description is looked at only for the
      *> class national: the three are filled with alphanumeric spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTSELE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET OWN-SET IS NATIVE
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS N"4" N"W".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F9 ASSIGN TO "srtsele9.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FE ASSIGN TO "srtselee.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FB ASSIGN TO "srtseleb.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SL ASSIGN TO "srtselel.srt".
       DATA DIVISION.
       FILE SECTION.
       FD F9 CODE-SET IS OWN-SET.
       01 F9-E PIC 9(4) USAGE NATIONAL
           SELECT WHEN F9-IS.
          88 F9-IS VALUE 4242.
       01 F9-G SELECT WHEN OTHER.
          05 F9-GK PIC N(4).
       FD FE CODE-SET IS OWN-SET.
       01 FE-E PIC ZZZ9 USAGE NATIONAL
           SELECT WHEN FE-IS.
          88 FE-IS VALUE N"  42".
       01 FE-G SELECT WHEN OTHER.
          05 FE-GK PIC N(4).
       FD FB CODE-SET IS OWN-SET.
       01 FB-E PIC 1(4) USAGE NATIONAL
           SELECT WHEN FB-IS.
          88 FB-IS VALUE B"1010".
       01 FB-G SELECT WHEN OTHER.
          05 FB-GK PIC N(4).
       SD SL.
       01 SL-R PIC N(8).
       WORKING-STORAGE SECTION.
       01 EOF-SW PIC X.
       01 R PIC N(8).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F9
           MOVE 4242 TO F9-E
           WRITE F9-E
           CLOSE F9
           OPEN OUTPUT FE
           MOVE 42 TO FE-E
           WRITE FE-E
           CLOSE FE
           OPEN OUTPUT FB
           MOVE B"1010" TO FB-E
           WRITE FB-E
           CLOSE FB
           DISPLAY "NUMERIC"
           SORT SL ON ASCENDING KEY SL-R
               USING F9 OUTPUT PROCEDURE IS SHOW-SL
           DISPLAY "NUMERIC-EDITED"
           SORT SL ON ASCENDING KEY SL-R
               USING FE OUTPUT PROCEDURE IS SHOW-SL
           DISPLAY "BOOLEAN"
           SORT SL ON ASCENDING KEY SL-R
               USING FB OUTPUT PROCEDURE IS SHOW-SL
           STOP RUN.
       SHOW-SL.
           MOVE "N" TO EOF-SW
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SL
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END PERFORM SHOW-R
               END-RETURN
           END-PERFORM.
       SHOW-R.
           MOVE SL-R TO R
           IF (R (1:4) = N"4242" OR N"  42" OR N"1010")
              AND R (5:1) = N" " AND R (6:1) = N" "
              AND R (7:1) = N" " AND R (8:1) = N" "
               DISPLAY "  VALUE AND NATIONAL SPACES"
           ELSE
               DISPLAY "  WRONG FILL"
           END-IF.
