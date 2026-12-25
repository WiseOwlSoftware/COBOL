      *>--- conformance-case
      *> id: read_line_sequential_national_fill
      *> rules: [GR-14.9.30.4-15]
      *> accept: {from: 2023}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.4 GR15: for a line sequential file the area
      *> right of the last character read "is padded with trailing
      *> spaces", and "If the record-area associated with file-name-1
      *> is specified implicitly or explicitly as national, a trailing
      *> space is defined to be the national space character." The line
      *> has the two national characters X and Y, the record of R has
      *> four, so after the READ N4 is N"XY" and two national spaces. A
      *> compiler that pads with the bytes of alphanumeric spaces shows
      *> other characters. The characters of a line sequential file are
      *> the implementor's: where they do not include the national ones
      *> the WRITE has the status 71, and no national record shows this
      *> rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3RNF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT W ASSIGN TO "A3RNF.TXT"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS SW.
           SELECT R ASSIGN TO "A3RNF.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  W.
       01  N2 PIC N(2).
       FD  R.
       01  N4 PIC N(4).
       WORKING-STORAGE SECTION.
       01  SW PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON W.
       D1-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT W
           MOVE N"XY" TO N2
           WRITE N2
           IF SW = "71"
               DISPLAY "NATIONAL SPACES"
               STOP RUN
           END-IF
           CLOSE W
           OPEN INPUT R
           MOVE ALL N"Z" TO N4
           READ R
           IF N4 = N"XY  "
               DISPLAY "NATIONAL SPACES"
           ELSE
               DISPLAY "OTHER CHARACTERS"
           END-IF
           CLOSE R
           STOP RUN.
