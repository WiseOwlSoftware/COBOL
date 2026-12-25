      *>--- conformance-case
      *> id: sort_table_key_collating_by_class
      *> rules: [GR-14.9.40.4-5, 2014-GR-14.9.36.3-5,
      *>    2014-FMT-14.9.36.1, 2002-FMT-14.8.36.1, 2002-GR-14.8.36.3-5,
      *>    FMT-14.9.40.2, GR-8.1.5-p2, 2014-GR-8.1.4-p2,
      *>    2002-GR-8.1.4-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Fails if a key takes the collating sequence of another class,
      *> or the program's where the statement names one for its class.
      *> §2023:14.9.40.4 GR5 (§2014:14.9.36.3 GR5, §2002:14.8.36.3 GR5):
      *> a sequence of the COLLATING SEQUENCE phrase comes first,
      *> "Second, the collating sequence established as the program
      *> collating sequence"; for the keys of class national the
      *> national ones, for class alphanumeric the alphanumeric ones.
      *> Program: C B A alphanumeric, B A C national. Statement: B C A
      *> alphanumeric, C A B national.
      *> N1: no phrase, B A C. N2: FOR NATIONAL, C A B. N3: FOR
      *> ALPHANUMERIC alone, B A C. A1: no phrase, C B A. A2: both, B C
      *> A. A3: FOR NATIONAL alone, C B A.
      *> A4, N4: IS and both alphabet-names, B C A and C A B. A5, N5: FOR
      *> NATIONAL first and then FOR ALPHANUMERIC, the same
      *> (§2023:14.9.40.2, format 2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTTBCOL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE
               FOR ALPHANUMERIC IS CBA
               FOR NATIONAL IS N-BAC.
       SPECIAL-NAMES.
           ALPHABET CBA IS "CBA"
           ALPHABET BCA IS "BCA"
           ALPHABET N-BAC FOR NATIONAL IS N"BAC"
           ALPHABET N-CAB FOR NATIONAL IS N"CAB".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TN.
          05 EN OCCURS 3 TIMES.
             10 KN PIC N.
             10 PN PIC X.
       01 TA.
          05 EA OCCURS 3 TIMES.
             10 KA PIC X.
       PROCEDURE DIVISION.
       M-P.
           PERFORM FILL
           SORT EN ON ASCENDING KEY KN
           DISPLAY "N1 " PN (1) PN (2) PN (3)
           PERFORM FILL
           SORT EN ON ASCENDING KEY KN
               COLLATING SEQUENCE FOR NATIONAL IS N-CAB
           DISPLAY "N2 " PN (1) PN (2) PN (3)
           PERFORM FILL
           SORT EN ON ASCENDING KEY KN
               COLLATING SEQUENCE FOR ALPHANUMERIC IS BCA
           DISPLAY "N3 " PN (1) PN (2) PN (3)
           SORT EA ON ASCENDING KEY KA
           DISPLAY "A1 " KA (1) KA (2) KA (3)
           PERFORM FILL
           SORT EA ON ASCENDING KEY KA
               COLLATING SEQUENCE FOR ALPHANUMERIC IS BCA
                   FOR NATIONAL IS N-CAB
           DISPLAY "A2 " KA (1) KA (2) KA (3)
           PERFORM FILL
           SORT EA ON ASCENDING KEY KA
               COLLATING SEQUENCE FOR NATIONAL IS N-CAB
           DISPLAY "A3 " KA (1) KA (2) KA (3)
           PERFORM FILL
           SORT EA ON ASCENDING KEY KA
               COLLATING SEQUENCE IS BCA N-CAB
           DISPLAY "A4 " KA (1) KA (2) KA (3)
           SORT EN ON ASCENDING KEY KN
               COLLATING SEQUENCE IS BCA N-CAB
           DISPLAY "N4 " PN (1) PN (2) PN (3)
           PERFORM FILL
           SORT EA ON ASCENDING KEY KA
               COLLATING SEQUENCE FOR NATIONAL IS N-CAB
                   FOR ALPHANUMERIC IS BCA
           DISPLAY "A5 " KA (1) KA (2) KA (3)
           SORT EN ON ASCENDING KEY KN
               COLLATING SEQUENCE FOR NATIONAL IS N-CAB
                   FOR ALPHANUMERIC IS BCA
           DISPLAY "N5 " PN (1) PN (2) PN (3)
           STOP RUN.
       FILL.
           MOVE N"A" TO KN (1)
           MOVE "A" TO PN (1) KA (1)
           MOVE N"B" TO KN (2)
           MOVE "B" TO PN (2) KA (2)
           MOVE N"C" TO KN (3)
           MOVE "C" TO PN (3) KA (3).
