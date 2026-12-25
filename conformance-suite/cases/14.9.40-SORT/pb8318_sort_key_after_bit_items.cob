      *>--- conformance-case
      *> id: pb8318_sort_key_after_bit_items
      *> rules: [GR-14.9.40.4-2, GR-14.9.24.4-3, GR-8.5.1.6.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the device form of a boolean or national item in DISPLAY
      *> is the implementor's (§2023:14.9.11.4 GR1).
      *>
      *> kb/Work PB8318: a sort key and a merge key that follow usage bit
      *> items.
      *>
      *> ISO 14.9.40.4 GR2: the key data items "determine the order in which
      *> records are returned from the file referenced by file-name-1".
      *> 8.5.1.6.3 packs the eight occurrences of SB into one byte, so SK is
      *> the second character of the record, and SC and SD1 into one, so SL is
      *> the fourth. A key taken from where it would be if each bit item had a
      *> byte of its own lies past the record, and the records keep the order
      *> they were released in.
      *>
      *> S  ascending on SK: a, b, c.
      *> M  A1 holds c7 b6 a5 (descending on SL and so on SK) and A2 f2 d1:
      *>    merged descending on the second character f, d, c, b, a. The last
      *>    pair of the first byte is 11 for the two of A2 and 01 for the rest.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8318SK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "P8318S1".
           SELECT S2 ASSIGN TO "P8318S2".
           SELECT A1 ASSIGN TO "P8318S3".
           SELECT A2 ASSIGN TO "P8318S4".
           SELECT A3 ASSIGN TO "P8318S5".
       DATA DIVISION.
       FILE SECTION.
       SD S.
       01 SR.
          05 SB PIC 1 USAGE BIT OCCURS 8.
          05 SK PIC X.
          05 SC PIC 1(4) USAGE BIT.
          05 SD1 PIC 1(4) USAGE BIT.
          05 SL PIC 9.
       SD S2.
       01 S2R.
          05 PIC 1 USAGE BIT OCCURS 8.
          05 S2K PIC X.
          05 PIC 1(8) USAGE BIT.
          05 PIC X.
       FD A1.
       01 A1R PIC X(4).
       FD A2.
       01 A2R PIC X(4).
       FD A3.
       01 A3R.
          05 A3B PIC 1(2) USAGE BIT OCCURS 4.
          05 A3K PIC X.
          05 A3C PIC 1(8) USAGE BIT.
          05 A3L PIC X.
       WORKING-STORAGE SECTION.
       01 EOF-SW PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT S ON ASCENDING KEY SK
               INPUT PROCEDURE IP OUTPUT PROCEDURE OP.
           SORT S ON DESCENDING KEY SL
               INPUT PROCEDURE IP GIVING A1.
           SORT S ON DESCENDING KEY SK
               INPUT PROCEDURE IP2 GIVING A2.
           MERGE S2 ON DESCENDING KEY S2K USING A2 A1 GIVING A3.
           OPEN INPUT A3.
           PERFORM UNTIL EOF-SW = 1
               READ A3 AT END MOVE 1 TO EOF-SW
                   NOT AT END DISPLAY "M " A3K A3L " " A3B (4)
               END-READ
           END-PERFORM.
           CLOSE A3.
           STOP RUN.
       IP.
           PERFORM FILL. MOVE "c" TO SK. MOVE 7 TO SL. RELEASE SR.
           PERFORM FILL. MOVE "a" TO SK. MOVE 5 TO SL. RELEASE SR.
           PERFORM FILL. MOVE "b" TO SK. MOVE 6 TO SL. RELEASE SR.
       IP2.
           PERFORM FILL. MOVE B"1" TO SB (7).
           MOVE "d" TO SK. MOVE 1 TO SL. RELEASE SR.
           PERFORM FILL. MOVE B"1" TO SB (7).
           MOVE "f" TO SK. MOVE 2 TO SL. RELEASE SR.
       OP. RETURN S AT END EXIT PARAGRAPH END-RETURN
           DISPLAY "S " SK SL " " SB (8) SC. GO TO OP.
       FILL. MOVE B"0" TO SB (1) SB (2) SB (3) SB (4) SB (5) SB (6)
               SB (7). MOVE B"1" TO SB (8).
           MOVE B"0011" TO SC SD1.
