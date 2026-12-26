      *>--- conformance-case
      *> id: select_when_gives_the_entry_of_the_code_set
      *> rules: [GR-13.18.51.4-3, 2014-GR-13.18.51.3-3,
      *>    2002-GR-13.16.49.3-3]
      *> accept: {from: 2002}
      *> requires: [A.1-129, A.3-15, A.3-27, A.3-32, A.3-35, A.4.8, A.4.13]
      *> source-format: fixed
      *>---
      *> §2023:13.18.51.4 GR3: "When the evaluation is true, the
      *> associated record description entry is selected for use with
      *> the CODE-SET and FORMAT clauses. The evaluation is always true
      *> when the OTHER phrase is specified." (§2014:13.18.51.3 GR3,
      *> §2002:13.16.49.3 GR3.) The code set converts the items of usage
      *> display of the selected entry (§2023:13.18.13.4 GR4). REC-A,
      *> for the key A, has an item of 16 bits between two text items;
      *> REC-B, for each other key, is text alone. SUITE-CODE-NAME has
      *> other codes than the native ones for the characters used here.
      *> MA and MB are the same file without the CODE-SET clause: in the
      *> first record the bits are kept and the text converted, in the
      *> second one every character is converted. F gives both records
      *> back. Fails if each record is converted by the first entry, or
      *> every byte of each record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10SWCS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET OTHER-SET IS SUITE-CODE-NAME.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m10swcs.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT MA ASSIGN TO "m10swcs.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT MB ASSIGN TO "m10swcs.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS
           CODE-SET IS OTHER-SET.
       01  REC-A SELECT WHEN IS-A.
           05  A-K PIC X.
               88  IS-A VALUE "A".
           05  A-N PIC 1(16) USAGE BIT.
           05  A-T PIC X(3).
       01  REC-B SELECT WHEN OTHER.
           05  B-K PIC X.
           05  B-T PIC X(7).
       FD  MA RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS.
       01  M-A.
           05  MA-K PIC X.
           05  MA-N PIC 1(16) USAGE BIT.
           05  MA-T PIC X(3).
       FD  MB RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS.
       01  M-B PIC X(8).
       WORKING-STORAGE SECTION.
       01  W-A.
           05  WA-K PIC X VALUE "A".
           05  WA-N PIC 1(16) USAGE BIT
               VALUE B"0100000101000010".
           05  WA-T PIC X(3) VALUE "BA1".
       01  W-B PIC X(8) VALUE "BA1B2A34".
       01  I PIC 9.
       01  SAME-CODES PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           WRITE FILE F FROM W-A
           WRITE FILE F FROM W-B
           CLOSE F
           OPEN INPUT MA MB
           READ MA AT END DISPLAY "NO RECORD" END-READ
           IF MA-N = WA-N
               DISPLAY "BITS KEPT"
           ELSE
               DISPLAY "BITS CONVERTED"
           END-IF
           MOVE 0 TO SAME-CODES
           IF MA-K = "A" ADD 1 TO SAME-CODES END-IF
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               IF MA-T (I:1) = WA-T (I:1)
                   ADD 1 TO SAME-CODES
               END-IF
           END-PERFORM
           PERFORM SHOW-P
           READ MB AT END DISPLAY "NO RECORD" END-READ
           READ MB AT END DISPLAY "NO RECORD" END-READ
           MOVE 0 TO SAME-CODES
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 8
               IF M-B (I:1) = W-B (I:1)
                   ADD 1 TO SAME-CODES
               END-IF
           END-PERFORM
           PERFORM SHOW-P
           CLOSE MA MB
           OPEN INPUT F
           READ F AT END DISPLAY "NO RECORD" END-READ
           IF REC-A = W-A
               DISPLAY "A READ BACK"
           ELSE
               DISPLAY "A CHANGED"
           END-IF
           READ F AT END DISPLAY "NO RECORD" END-READ
           IF REC-B = W-B
               DISPLAY "B READ BACK"
           ELSE
               DISPLAY "B CHANGED"
           END-IF
           CLOSE F
           STOP RUN.
       SHOW-P.
           IF SAME-CODES = 0
               DISPLAY "EVERY CHARACTER CONVERTED"
           ELSE
               DISPLAY "CHARACTERS NOT CONVERTED"
           END-IF.
