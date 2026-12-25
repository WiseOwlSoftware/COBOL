      *>--- conformance-case
      *> id: pb7029-data-description-entry-forms-85
      *> rules: [1985-GR-VI.5.3.4-1, 1985-SR-VI.5.3.3-3,
      *>    1985-SR-VI.5.3.3-4, 1985-SR-VI.5.2.2-p1, 1985-FMT-VI.5.3.2,
      *>    1985-GR-VI.5.3.4-2, 1985-FMT-VI.5.15.2]
      *> accept: [85]
      *> requires: [A.3-15, A.3-23]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.3.2 (THE DATA DESCRIPTION ENTRY), format 1 with its USAGE words, SIGN, both OCCURS
      *> forms with KEY and INDEXED phrases and the optional words, SYNCHRONIZED, JUSTIFIED, BLANK WHEN
      *> ZERO and VALUE, and format 2, the condition-name entry with VALUE IS, VALUES ARE and THROUGH or
      *> THRU. §1985:VI.5.3.4 GR1, "The clauses SYNCHRONIZED, PICTURE, JUSTIFIED, and BLANK WHEN ZERO
      *> must not be specified except for an elementary data item": each is written on an elementary
      *> item here and the groups carry none. §1985:VI.5.3.3 SR3, a PICTURE for every elementary item
      *> "except an index data item and the subject of the RENAMES clause"; SR4, "The words THRU and
      *> THROUGH are equivalent", both used below.
      *> Expected values:
      *> - DD-A "AB" with JUSTIFIED RIGHT: the VALUE is aligned as for an alphanumeric item, "initialization
      *>   is not affected by any BLANK WHEN ZERO or JUSTIFIED clause" (§1985:VI.5.15.4 GR1c): "[AB ]";
      *>   moving "XY" to the three-position item right-justifies it: "[ XY]".
      *> - DD-B, SIGN LEADING SEPARATE, -12, read through the group item DD-AB that renames DD-A THRU
      *>   DD-B: " XY" and "-012" (§1985:VI.5.12.4 GR6 a and c): " XY-012".
      *> - DD-C 7, DD-D 100, DD-E 5, DD-F 3, DD-H 12345 compare equal to their values; DD-G equals 9.
      *> - the index data item DD-I takes the value of index-name IX-A (2) by SET and gives it to IX-B
      *>   (§1985:VI.5.14.3 SR5 allows it in SET and a relation condition).
      *> - the condition-names of CN-N, for N = 9 10 19 20 25 26 30 32 35 39 41 49 50: LOW is 1 THRU 9,
      *>   MID 10 THROUGH 19, TWO 20, 21 THRU 25 and 30, ODD 31, 33, 35 THROUGH 39 and 41 THRU 49, ONE 50;
      *>   the flag line puts L, M, T, O or 1 in its position when the name is true,
      *>   after the two-digit value (moved to an alphanumeric item to be shown).
      *> - SEARCH ALL over TB1 (K ascending, D descending: rows 1/9, 2/8, 3/7) for K = 2 and D = 8 finds
      *>   row 2; over TB2 (K = 2 4 6, DEPENDING value 3) K = 6 is at row 3, and with the DEPENDING value
      *>   2 only two rows are searched, so K = 6 is not found.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDFORMS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  POS PIC 9.
       77  CN-TXT PIC XX.
       01  DD-REC.
           05  DD-A PIC X(3) JUSTIFIED RIGHT VALUE "AB".
           05  DD-B PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER
               VALUE -12.
           05  DD-C PIC S9(3) TRAILING VALUE 7.
           05  DD-D PIC S9(4) COMP SYNC LEFT VALUE 100.
           05  DD-E PIC S9(4) USAGE IS BINARY SYNCHRONIZED RIGHT
               VALUE 5.
           05  DD-F PIC 9(3) COMPUTATIONAL SYNC VALUE 3.
           05  DD-G PIC 9(3) USAGE DISPLAY VALUE 9.
           05  DD-H PIC S9(5) PACKED-DECIMAL VALUE 12345.
           05  DD-I USAGE IS INDEX.
       66  DD-AB RENAMES DD-A THRU DD-B.
       01  CN-REC.
           05  CN-N PIC 99 VALUE 15.
               88  CN-LOW VALUE 1 THRU 9.
               88  CN-MID VALUE IS 10 THROUGH 19.
               88  CN-TWO VALUES ARE 20 21 THRU 25 30.
               88  CN-ODD VALUES 31 33 35 THROUGH 39 41 THRU 49.
               88  CN-ONE VALUE IS 50.
       01  FLAGS PIC X(5).
       01  TB-REC.
           05  TB1 OCCURS 3 TIMES ASCENDING KEY IS TB1-K
                   DESCENDING KEY TB1-D INDEXED BY IX-A IX-B.
               10  TB1-K PIC 9.
               10  TB1-D PIC 9.
           05  TB2-N PIC 9 VALUE 3.
           05  TB2 OCCURS 1 TO 4 TIMES DEPENDING ON TB2-N
                   ASCENDING TB2-K INDEXED BY IX-C.
               10  TB2-K PIC 9.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "[" DD-A "]".
           MOVE "XY" TO DD-A.
           DISPLAY "[" DD-A "]".
           IF DD-C = 7 DISPLAY "DD-C OK" ELSE DISPLAY "DD-C BAD".
           IF DD-D = 100 DISPLAY "DD-D OK" ELSE DISPLAY "DD-D BAD".
           IF DD-E = 5 DISPLAY "DD-E OK" ELSE DISPLAY "DD-E BAD".
           IF DD-F = 3 DISPLAY "DD-F OK" ELSE DISPLAY "DD-F BAD".
           IF DD-G = 9 DISPLAY "DD-G OK" ELSE DISPLAY "DD-G BAD".
           IF DD-H = 12345 DISPLAY "DD-H OK" ELSE DISPLAY "DD-H BAD".
           DISPLAY DD-AB.
           SET IX-A TO 2.
           SET DD-I TO IX-A.
           SET IX-B TO DD-I.
           SET POS TO IX-B.
           IF DD-I = IX-A
               DISPLAY "DD-I OK"
           ELSE
               DISPLAY "DD-I BAD".
           IF POS = 2 DISPLAY "IX-B=2" ELSE DISPLAY "IX-B BAD".
           MOVE 9 TO CN-N. PERFORM SHOW-FLAGS.
           MOVE 10 TO CN-N. PERFORM SHOW-FLAGS.
           MOVE 19 TO CN-N. PERFORM SHOW-FLAGS.
           MOVE 20 TO CN-N. PERFORM SHOW-FLAGS.
           MOVE 25 TO CN-N. PERFORM SHOW-FLAGS.
           MOVE 26 TO CN-N. PERFORM SHOW-FLAGS.
           MOVE 30 TO CN-N. PERFORM SHOW-FLAGS.
           MOVE 32 TO CN-N. PERFORM SHOW-FLAGS.
           MOVE 35 TO CN-N. PERFORM SHOW-FLAGS.
           MOVE 39 TO CN-N. PERFORM SHOW-FLAGS.
           MOVE 41 TO CN-N. PERFORM SHOW-FLAGS.
           MOVE 49 TO CN-N. PERFORM SHOW-FLAGS.
           MOVE 50 TO CN-N. PERFORM SHOW-FLAGS.
           MOVE 1 TO TB1-K (1). MOVE 9 TO TB1-D (1).
           MOVE 2 TO TB1-K (2). MOVE 8 TO TB1-D (2).
           MOVE 3 TO TB1-K (3). MOVE 7 TO TB1-D (3).
           SEARCH ALL TB1
               AT END DISPLAY "TB1 NOT FOUND"
               WHEN TB1-K (IX-A) = 2 AND TB1-D (IX-A) = 8
                   SET POS TO IX-A
                   IF POS = 2
                       DISPLAY "TB1 AT 2"
                   ELSE
                       DISPLAY "TB1 AT ?"
                   END-IF.
           MOVE 2 TO TB2-K (1). MOVE 4 TO TB2-K (2).
           MOVE 6 TO TB2-K (3).
           SEARCH ALL TB2
               AT END DISPLAY "TB2 NOT FOUND"
               WHEN TB2-K (IX-C) = 6
                   SET POS TO IX-C
                   IF POS = 3
                       DISPLAY "TB2 AT 3"
                   ELSE
                       DISPLAY "TB2 AT ?"
                   END-IF.
           MOVE 2 TO TB2-N.
           SEARCH ALL TB2
               AT END DISPLAY "TB2 NOT FOUND"
               WHEN TB2-K (IX-C) = 6
                   SET POS TO IX-C
                   DISPLAY "TB2 FOUND".
           STOP RUN.
       SHOW-FLAGS.
           MOVE "-----" TO FLAGS.
           IF CN-LOW MOVE "L" TO FLAGS (1:1).
           IF CN-MID MOVE "M" TO FLAGS (2:1).
           IF CN-TWO MOVE "T" TO FLAGS (3:1).
           IF CN-ODD MOVE "O" TO FLAGS (4:1).
           IF CN-ONE MOVE "1" TO FLAGS (5:1).
           MOVE CN-N TO CN-TXT.
           DISPLAY CN-TXT " " FLAGS.
