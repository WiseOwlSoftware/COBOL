      *>--- conformance-case
      *> id: read_line_sequential_pads_a_short_line
      *> rules: [GR-14.9.30.4-15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.4 GR15: "For a line sequential file, if the
      *> number of bytes in the record that is read is less than the
      *> minimum size specified by the record description entries for
      *> file-name-1, the portion of the record area that is to the
      *> right of the last valid character read is padded with
      *> trailing spaces."
      *> The record description entry of L has five characters and
      *> there is no RECORD clause, so five is the minimum and the
      *> maximum size of the file too. The WRITE statement transfers
      *> two characters: "any spaces to the right of the rightmost
      *> non-space character are not transferred" (§2023:14.9.51.4
      *> GR21). The record area holds asterisks before the READ.
      *> The second line has exactly five characters, the maximum size.
      *> GR15 gives '06' only "If the number of bytes in the record that
      *> is read is greater than the maximum size", so the status of its
      *> READ is '00', and the third READ gives the third line, not the
      *> empty rest of the second.
      *> M has record description entries of three and of eight
      *> characters. Its line has two, fewer than the minimum size, and
      *> all of the record area to the right of them is spaces, not only
      *> the part up to the minimum size.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDLSPAD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L ASSIGN TO "rdlspad.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS ST.
           SELECT M ASSIGN TO "rdlspadm.txt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD L.
       01 L-R PIC X(5).
       FD M.
       01 M-S PIC X(3).
       01 M-L PIC X(8).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT L
           MOVE "AB" TO L-R
           WRITE L-R
           MOVE "ABCDE" TO L-R
           WRITE L-R
           MOVE "XY" TO L-R
           WRITE L-R
           CLOSE L
           OPEN INPUT L
           MOVE ALL "*" TO L-R
           READ L
           DISPLAY "[" L-R "]"
           READ L
           DISPLAY ST " [" L-R "]"
           READ L
           DISPLAY ST " [" L-R "]"
           CLOSE L
           OPEN OUTPUT M
           MOVE "AB" TO M-S
           WRITE M-S
           CLOSE M
           OPEN INPUT M
           MOVE ALL "*" TO M-L
           READ M
           DISPLAY "[" M-L "]"
           CLOSE M
           STOP RUN.
