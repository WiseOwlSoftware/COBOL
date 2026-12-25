      *>--- conformance-case
      *> id: suite02_formatted_before_the_code_set
      *> rules: [2002-GR-13.16.13.3-5, 2014-GR-13.18.13.3-5,
      *>    GR-13.18.13.4-5]
      *> accept: {from: 2002}
      *> requires: [A.1-129, A.1-84, A.3-15, A.3-27, A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:13.16.13.3 GR5 (§2014:13.18.13.3 GR5, §2023:13.18.13.4
      *> GR5): with a FORMAT clause the order is "formatting first,
      *> then code-set conversion during output operations", and
      *> "code-set conversion first, then formatting during input
      *> operations".
      *> OTHER-SET represents each of the digits 1 to 4 by
      *> another character code than the native set (the harness
      *> promises it). F has a binary item in a record that a SELECT
      *> WHEN clause selects. FORMAT NUMERIC DATA makes the item
      *> digits.
      *> C reads the file with the same CODE-SET clause and no FORMAT
      *> clause. Formatted first, the medium holds the codes of
      *> OTHER-SET for 1234, and C gets the characters 1234. Converted
      *> first, the bytes of the binary number are converted and the
      *> digits put on the medium have their native codes, which C
      *> takes for other characters.
      *> N reads the medium with neither clause: the native digits are
      *> not there.
      *> F then reads its own record. The medium is known to be the
      *> formatted number in OTHER-SET, so only the conversion first
      *> and the formatting after it give 1234 back.
      *> N opens a file made under another code set; the program
      *> assumes that OPEN does not validate the code set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02FBC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET OTHER-SET IS SUITE-CODE-NAME.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s02fbc.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT C ASSIGN TO "s02fbc.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT N ASSIGN TO "s02fbc.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS
           FORMAT NUMERIC DATA
           CODE-SET IS OTHER-SET.
       01  F-REC SELECT WHEN F-IS-N.
           05  F-KEY PIC X.
               88  F-IS-N VALUE "A".
           05  F-N PIC 9(4) BINARY.
       01  F-OTHER SELECT WHEN OTHER.
           05  FILLER PIC X(3).
       FD  C RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS
           CODE-SET IS OTHER-SET.
       01  C-REC PIC X(40).
       FD  N RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS.
       01  N-REC PIC X(40).
       WORKING-STORAGE SECTION.
       01  M     PIC X(40).
       01  K     PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "A" TO F-KEY.
           MOVE 1234 TO F-N.
           WRITE F-REC.
           CLOSE F.
           OPEN INPUT C.
           MOVE SPACES TO C-REC.
           READ C AT END DISPLAY "NO RECORD" END-READ.
           MOVE C-REC TO M.
           CLOSE C.
           DISPLAY "UNDER THE CODE SET: " WITH NO ADVANCING.
           PERFORM LOOK-P.
           OPEN INPUT N.
           MOVE SPACES TO N-REC.
           READ N AT END DISPLAY "NO RECORD" END-READ.
           MOVE N-REC TO M.
           CLOSE N.
           DISPLAY "UNDER THE NATIVE SET: " WITH NO ADVANCING.
           PERFORM LOOK-P.
           OPEN INPUT F.
           MOVE 0 TO F-N.
           READ F AT END DISPLAY "NO RECORD" END-READ.
           IF F-N = 1234
               DISPLAY "READ BACK 1234"
           ELSE
               DISPLAY "READ BACK ANOTHER NUMBER"
           END-IF.
           CLOSE F.
           STOP RUN.
       LOOK-P.
           MOVE 0 TO K.
           INSPECT M TALLYING K FOR ALL "1234".
           IF K = 1
               DISPLAY "THE NUMBER"
           ELSE
               DISPLAY "NO NUMBER"
           END-IF.
