      *>--- conformance-case
      *> id: pb537_sign_clause_subjects
      *> rules: [SR-13.18.52.3-1]
      *> accept: [85, 2002]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> ISO 13.18.52.3 SR1: "The SIGN clause may be specified only for: - a numeric data or screen description
      *> entry whose picture character-string contains the symbol 'S' - a numeric report group description
      *> entry whose picture character-string contains the symbol 'S' - an alphanumeric group item, national
      *> group item, or strongly-typed group item."  SR2: "The usage of an elementary item for which the SIGN
      *> clause is specified shall be display or national."  Every SIGN clause below is on a subject SR1 admits,
      *> with a usage SR2 admits - kb/Work PB537's screen must accept each one, including a group whose SIGN
      *> clause covers an ALPHANUMERIC subordinate (SR1 speaks of the entry that specifies the clause, and
      *> 13.18.52.4 GR1 applies it "for each numeric item subordinate to the group"), and a numeric report group
      *> description entry. A group whose USAGE clause makes a SIGNED subordinate binary is legal by the 2023 text
      *> (SR2 speaks of an ELEMENTARY item for which the clause is specified) but not by COBOL-85, whose SIGN rules
      *> require "the numeric data description entries to which the SIGN clause applies" to be USAGE DISPLAY
      *> (kb/Work PB1319; the derived 2002 edge, VCR row 7.40): that subject is the 2002 golden
      *> pb1319_sign_group_subjects_2002, and its 85 refusal is conformance:negative/pb1319-sign-group-comp-85.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  13.18.52.4 GR6 a)/b): with SEPARATE CHARACTER the sign occupies the
      *> leading (or trailing) character position, '+' for positive and '-' for negative.
      *>   A  PIC S9(3) SIGN LEADING SEPARATE VALUE -12     -> "-012"
      *>   G  (SIGN TRAILING SEPARATE) = GX "AB" + GN S9(2) -7 -> GX = "AB", GN = "07-"
      *>   B  PIC S9(2) SIGN TRAILING SEPARATE VALUE +5      -> "05+"
      *>   The report item COLUMN 1 PIC S9(3) SIGN LEADING SEPARATE SOURCE WN, WN = -5, is "-005" (13.18.53.4 GR1's
      *>   implicit MOVE into the printable item, then GR6); the report file is read back one character per record
      *>   (the pb482 precedent - LINE SEQUENTIAL is a COBOL-2023 introduction) keeping '-', '+' and digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB537SGN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb537sgn.rpt".
           SELECT RDR ASSIGN TO "pb537sgn.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS R-1.
       FD RDR.
       01 R-CHAR PIC X.
       WORKING-STORAGE SECTION.
       01 A  PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER VALUE -12.
       01 G  SIGN IS TRAILING SEPARATE.
          05 GX PIC X(2) VALUE "AB".
          05 GN PIC S9(2) VALUE -7.
       01 B  PIC S9(2) SIGN TRAILING SEPARATE VALUE +5.
       01 WN PIC S9(3) VALUE -5.
       01 EOF-SW PIC 9 VALUE 0.
       01 NIMG PIC 99 VALUE 0.
       01 IMG PIC X(10) VALUE SPACES.
       01  A-E PIC +999.
       01  GN-E PIC 99+.
       01  B-E PIC 99+.
       REPORT SECTION.
       RD R-1 PAGE LIMIT IS 10 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC S9(3) SIGN IS LEADING SEPARATE SOURCE WN.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE A TO A-E
           DISPLAY "A=" A-E.
           MOVE GN TO GN-E
           DISPLAY "GX=" GX " GN=" GN-E.
           MOVE B TO B-E
           DISPLAY "B=" B-E.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE PRT.
           OPEN INPUT RDR.
           PERFORM UNTIL EOF-SW = 1
               READ RDR
                   AT END MOVE 1 TO EOF-SW
                   NOT AT END
                       IF R-CHAR IS NUMERIC OR R-CHAR = "-"
                          OR R-CHAR = "+"
                           ADD 1 TO NIMG
                           MOVE R-CHAR TO IMG(NIMG:1)
                       END-IF
               END-READ
           END-PERFORM.
           CLOSE RDR.
           DISPLAY "IMG=" IMG.
           STOP RUN.
