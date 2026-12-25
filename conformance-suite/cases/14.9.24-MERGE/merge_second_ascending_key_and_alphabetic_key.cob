      *>--- conformance-case
      *> id: merge_second_ascending_key_and_alphabetic_key
      *> rules: [2002-GR-14.8.23.3-3, 2014-GR-14.9.23.3-3,
      *>    GR-14.9.24.4-3, 2002-GR-14.8.23.3-5, 2014-GR-14.9.23.3-5,
      *>    GR-14.9.24.4-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.4 GR3 (§2014:14.9.23.3 GR3, §2002:14.8.23.3 GR3):
      *> "The words ASCENDING and DESCENDING are transitive across all
      *> occurrences of data-name-1 until another occurrence of the word
      *> ASCENDING or DESCENDING is encountered."
      *> KEYS: N1 is descending, N2 and N3 are ascending by the one word
      *> ASCENDING. The records 211 r, 212 p, 213 s, 111 t, 113 q come
      *> out in that order. Fails if N3 is taken as descending, by the
      *> word before, or not compared at all.
      *> GR5 a): "The collating sequence associated with alphabet-name-1
      *> applies to key data items of class alphabetic and
      *> alphanumeric". ALPHABETIC: AK is a PIC A key and the alphabet
      *> of the statement is C, B, A, so C u, B w, A v come out in that
      *> order. Fails if the key of class alphabetic is compared in
      *> another sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKEYS2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET S-A FOR ALPHANUMERIC IS "CBA".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgkeys1.dat".
           SELECT F2 ASSIGN TO "mrgkeys2.dat".
           SELECT SM ASSIGN TO "mrgkeys.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       FD F2.
       01 R2 PIC X(5).
       SD SM.
       01 SM-REC.
          05 N1 PIC 9.
          05 N2 PIC 9.
          05 N3 PIC 9.
          05 AK PIC A.
          05 TAG PIC X.
       WORKING-STORAGE SECTION.
       01 SHOWN PIC X(6).
       01 P PIC 9.
       01 E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2
           MOVE "212Ap" TO R1 WRITE R1
           MOVE "113Aq" TO R1 WRITE R1
           MOVE "211Ar" TO R2 WRITE R2
           MOVE "213As" TO R2 WRITE R2
           MOVE "111At" TO R2 WRITE R2
           CLOSE F1 F2
           MERGE SM ON DESCENDING KEY N1 ASCENDING KEY N2 N3
               USING F1 F2 OUTPUT PROCEDURE IS SHOW-P
           DISPLAY "KEYS " SHOWN
           OPEN OUTPUT F1 F2
           MOVE "000Cu" TO R1 WRITE R1
           MOVE "000Av" TO R1 WRITE R1
           MOVE "000Bw" TO R2 WRITE R2
           CLOSE F1 F2
           MERGE SM ON ASCENDING KEY AK
               COLLATING SEQUENCE IS S-A
               USING F1 F2 OUTPUT PROCEDURE IS SHOW-P
           DISPLAY "ALPHABETIC " SHOWN
           STOP RUN.
       SHOW-P.
           MOVE SPACES TO SHOWN
           MOVE 1 TO P
           MOVE "N" TO E
           PERFORM UNTIL E = "Y"
               RETURN SM
                   AT END MOVE "Y" TO E
                   NOT AT END
                       MOVE TAG TO SHOWN (P:1)
                       ADD 1 TO P
               END-RETURN
           END-PERFORM.
