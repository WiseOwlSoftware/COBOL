      *>--- conformance-case
      *> id: suite85_length_item_after_no_record
      *> rules: [1985-GR-VII.3.8.4-9]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.8.4 GR9: "the unsuccessful execution of a READ or
      *> RETURN statement does not alter the content of the data item
      *> referenced by data-name-1". Each file has one record, of 4
      *> characters. The first READ and the first RETURN are successful
      *> and place 4 in the item (GR10). Then 7 is moved to it, and
      *> the READ and the RETURN at the end of the file leave the 7.
      *> A compiler that clears the item, or gives it the size of the
      *> last record or of the largest one, prints 0, 4 or 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85LNR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s85lnr.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SF ASSIGN TO "s85lnr.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 9 CHARACTERS
           DEPENDING ON F-LEN.
       01  F-REC PIC X(9).
       SD  SF RECORD IS VARYING IN SIZE FROM 1 TO 9 CHARACTERS
           DEPENDING ON S-LEN.
       01  S-REC.
           02  S-KEY PIC X.
           02  FILLER PIC X(8).
       WORKING-STORAGE SECTION.
       01  F-LEN PIC 9.
       01  S-LEN PIC 9.
       01  LEN-E PIC X.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "ABCD" TO F-REC.
           MOVE 4 TO F-LEN.
           WRITE F-REC.
           CLOSE F.
           OPEN INPUT F.
           MOVE 1 TO F-LEN.
           READ F AT END DISPLAY "NO RECORD".
           MOVE F-LEN TO LEN-E.
           DISPLAY "READ " LEN-E.
           MOVE 7 TO F-LEN.
           READ F AT END DISPLAY "AT END".
           MOVE F-LEN TO LEN-E.
           DISPLAY "AFTER THE LAST READ " LEN-E.
           CLOSE F.
           SORT SF ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S.
           STOP RUN.
       IN-S SECTION.
       IN-P.
           MOVE "ABCD" TO S-REC.
           MOVE 4 TO S-LEN.
           RELEASE S-REC.
       OUT-S SECTION.
       OUT-P.
           MOVE 1 TO S-LEN.
           RETURN SF AT END DISPLAY "NO RECORD".
           MOVE S-LEN TO LEN-E.
           DISPLAY "RETURN " LEN-E.
           MOVE 7 TO S-LEN.
           RETURN SF AT END DISPLAY "AT END".
           MOVE S-LEN TO LEN-E.
           DISPLAY "AFTER THE LAST RETURN " LEN-E.
