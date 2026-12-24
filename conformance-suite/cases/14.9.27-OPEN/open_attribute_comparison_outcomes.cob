      *>--- conformance-case
      *> id: open_attribute_comparison_outcomes
      *> rules: [GR-14.9.27.4-10, 2002-GR-14.8.26.3-8,
      *>    2014-GR-14.9.26.3-8]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.26.3 GR8: at OPEN "the attributes of the file
      *> connector as specified in the file control paragraph and the
      *> file description entry are compared with the fixed file
      *> attributes of the physical file", and a mismatch makes the
      *> statement unsuccessful with the I-O status 39. "The
      *> implementor defines which of the fixed-file attributes are
      *> validated during the execution of the OPEN statement."
      *> The file is created with records of 10 bytes. ALIKE describes
      *> it alike, so there is no mismatch whatever is validated: its
      *> OPEN is successful, 00. WIDE describes records of 20 bytes,
      *> and the rule leaves two outcomes: the size is validated, the
      *> status is 39 and the file is not open, which a CLOSE shows
      *> with 42; or it is not validated, and the OPEN and the CLOSE
      *> are successful. The program accepts either and prints the same
      *> line.
      *> Fails if a mismatch gives another status, if a file is open
      *> after the status 39, if a matching connector is refused, or if
      *> the comparison harms the file: ALIKE reads its record at the
      *> end.
      *> 39 and 42 are critical: the USE procedure ends with RESUME, so
      *> what follows is not left to the implementor.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNCOMP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MADE ASSIGN TO "opncomp.dat"
               FILE STATUS IS W-ST.
           SELECT ALIKE ASSIGN TO "opncomp.dat"
               FILE STATUS IS W-ST.
           SELECT WIDE ASSIGN TO "opncomp.dat"
               FILE STATUS IS W-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  MADE RECORD CONTAINS 10 CHARACTERS.
       01  MADE-REC PIC X(10).
       FD  ALIKE RECORD CONTAINS 10 CHARACTERS.
       01  ALIKE-REC.
           05  ALIKE-1 PIC X(4).
           05  ALIKE-2 PIC X(6).
       FD  WIDE RECORD CONTAINS 20 CHARACTERS.
       01  WIDE-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  W-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       WIDE-USE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON WIDE.
       WIDE-USE-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT MADE
           MOVE "ABCDEFGHIJ" TO MADE-REC
           WRITE MADE-REC
           MOVE "KLMNOPQRST" TO MADE-REC
           WRITE MADE-REC
           CLOSE MADE
           OPEN INPUT ALIKE
           DISPLAY "ALIKE " W-ST
           CLOSE ALIKE
           OPEN INPUT WIDE
           EVALUATE W-ST
               WHEN "39"
                   CLOSE WIDE
                   IF W-ST = "42"
                       DISPLAY "WIDE: REFUSED OR NOT VALIDATED"
                   ELSE
                       DISPLAY "WIDE: 39, THEN CLOSE " W-ST
                   END-IF
               WHEN "00"
                   CLOSE WIDE
                   IF W-ST = "00"
                       DISPLAY "WIDE: REFUSED OR NOT VALIDATED"
                   ELSE
                       DISPLAY "WIDE: 00, THEN CLOSE " W-ST
                   END-IF
               WHEN OTHER
                   DISPLAY "WIDE: NEITHER OUTCOME, " W-ST
           END-EVALUATE
           OPEN INPUT ALIKE
           READ ALIKE AT END DISPLAY "NO RECORD" END-READ
           DISPLAY ALIKE-1 " " ALIKE-2 " " W-ST
           CLOSE ALIKE
           STOP RUN.
