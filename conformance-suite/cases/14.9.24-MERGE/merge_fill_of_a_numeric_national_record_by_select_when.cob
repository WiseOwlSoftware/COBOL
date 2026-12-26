      *>--- conformance-case
      *> id: merge_fill_of_a_numeric_national_record_by_select_when
      *> rules: [2002-GR-14.8.23.3-2, 2002-GR-14.8.23.3-13,
      *>    2014-GR-14.9.23.3-2, 2014-GR-14.9.23.3-13, GR-14.9.24.4-2,
      *>    GR-14.9.24.4-13]
      *> accept: {from: 2002}
      *> requires: [A.3-27, A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:14.8.23.3 GR2 b) and GR13 b) (§2014:14.9.23.3 GR2, GR13;
      *> §2023:14.9.24.4 GR2, GR13): with several record description
      *> entries and SELECT WHEN clauses, these select the description
      *> of the record. "When the record is described as a national
      *> data item or as an elementary data item of usage national and
      *> of category numeric, numeric-edited, or boolean, the record is
      *> filled with national space characters." c) "Otherwise, the
      *> record is filled with alphanumeric space characters."
      *> FU and FG have a numeric-edited, a boolean and a numeric
      *> elementary description of usage national. The OTHER one is a
      *> national item in FU and an alphanumeric group in FG. The
      *> records have two national characters: " 7", "10", "42" and
      *> "G1"; the first MERGE releases them from FU to records of
      *> four, the second returns them to records of four of FG, read
      *> back as RG. Characters 3 and 4 are national spaces, except in
      *> the group, which is filled as the group move of AS2 to AS4
      *> fills AS4.
      *> Fails if a selected numeric, numeric-edited or boolean
      *> description gets alphanumeric spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGSEL9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NSEQ.
       SPECIAL-NAMES.
           ALPHABET AL IS NATIVE
           ALPHABET NSEQ FOR NATIONAL IS UCS-4.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FU ASSIGN TO "mrgsel9u.dat".
           SELECT FU2 ASSIGN TO "mrgsel9v.dat".
           SELECT FG ASSIGN TO "mrgsel9g.dat".
           SELECT RG ASSIGN TO "mrgsel9g.dat".
           SELECT S4 ASSIGN TO "mrgsel9a.tmp".
           SELECT S2 ASSIGN TO "mrgsel9b.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  FU CODE-SET IS AL.
       01  FU-E PIC Z9 USAGE NATIONAL SELECT WHEN U-EDITED.
       01  FU-B PIC 1(2) USAGE NATIONAL SELECT WHEN U-BOOLEAN.
       01  FU-9 PIC 9(2) USAGE NATIONAL SELECT WHEN U-NUMERIC.
       01  FU-N PIC N(2) SELECT WHEN OTHER.
           88  U-EDITED VALUE N" 7".
           88  U-BOOLEAN VALUE N"10".
           88  U-NUMERIC VALUE N"42".
       FD  FU2.
       01  FU2-R PIC N(2).
       FD  FG CODE-SET IS AL.
       01  FG-E PIC ZZZ9 USAGE NATIONAL SELECT WHEN G-EDITED.
       01  FG-B PIC 1(4) USAGE NATIONAL SELECT WHEN G-BOOLEAN.
       01  FG-9 PIC 9(4) USAGE NATIONAL SELECT WHEN G-NUMERIC.
       01  FG-A SELECT WHEN OTHER.
           02  FG-K PIC N(2).
               88  G-EDITED VALUE N" 7".
               88  G-BOOLEAN VALUE N"10".
               88  G-NUMERIC VALUE N"42".
           02  FG-L PIC N(2).
       FD  RG.
       01  RG-R PIC N(4).
       01  RG-A.
           02  FILLER PIC N(4).
       SD  S4.
       01  S4-R PIC N(4).
       SD  S2.
       01  S2-R PIC N(2).
       WORKING-STORAGE SECTION.
       01  AS2.
           02  FILLER PIC N(2) VALUE N"G1".
       01  AS4.
           02  FILLER PIC N(4).
       01  R PIC N(4).
       01  RA.
           02  FILLER PIC N(4).
       01  AT-END PIC X.
       01  FROM-FG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE AS2 TO AS4
           OPEN OUTPUT FU FU2
           MOVE 7 TO FU-E
           WRITE FU-E
           MOVE B"10" TO FU-B
           WRITE FU-B
           MOVE 42 TO FU-9
           WRITE FU-9
           MOVE N"G1" TO FU-N
           WRITE FU-N
           CLOSE FU FU2
           DISPLAY "RELEASED"
           MERGE S4 ON ASCENDING KEY S4-R USING FU FU2
               OUTPUT PROCEDURE IS RELEASED-P
           DISPLAY "RETURNED"
           MERGE S2 ON ASCENDING KEY S2-R USING FU FU2 GIVING FG
           MOVE "N" TO AT-END
           MOVE "Y" TO FROM-FG
           OPEN INPUT RG
           PERFORM UNTIL AT-END = "Y"
               READ RG
                   AT END MOVE "Y" TO AT-END
                   NOT AT END
                       MOVE RG-R TO R
                       MOVE RG-A TO RA
                       PERFORM LOOK-P
               END-READ
           END-PERFORM
           CLOSE RG
           STOP RUN.
       RELEASED-P.
           MOVE "N" TO AT-END
           PERFORM UNTIL AT-END = "Y"
               RETURN S4
                   AT END MOVE "Y" TO AT-END
                   NOT AT END
                       MOVE S4-R TO R
                       PERFORM LOOK-P
               END-RETURN
           END-PERFORM.
       LOOK-P.
           EVALUATE TRUE
               WHEN R (1:2) = N" 7"
                   DISPLAY "  NUMERIC-EDITED" WITH NO ADVANCING
               WHEN R (1:2) = N"10"
                   DISPLAY "  BOOLEAN" WITH NO ADVANCING
               WHEN R (1:2) = N"42"
                   DISPLAY "  NUMERIC" WITH NO ADVANCING
               WHEN R (1:2) = N"G1"
                   DISPLAY "  OTHER" WITH NO ADVANCING
               WHEN OTHER
                   DISPLAY "  ANOTHER RECORD" WITH NO ADVANCING
           END-EVALUATE
           IF R (1:2) = N"G1" AND FROM-FG = "Y"
               IF RA = AS4
                   DISPLAY ": ALPHANUMERIC SPACES"
               ELSE
                   DISPLAY ": WRONG FILL"
               END-IF
           ELSE
               IF R (3:1) = N" " AND R (4:1) = N" "
                   DISPLAY ": NATIONAL SPACES"
               ELSE
                   DISPLAY ": WRONG FILL"
               END-IF
           END-IF.
