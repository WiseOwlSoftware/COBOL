      *>--- conformance-case
      *> id: suite02_sort_record_size_in_bytes
      *> rules: [GR-13.4.6.4-1, 2014-GR-13.4.5.3-1,
      *>    2002-GR-13.3.5.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.4.6.4 GR1 (§2014:13.4.5.3 GR1, §2002:13.3.5.3
      *> GR1): "The number of characters is specified in terms of
      *> bytes." The record of the sort file has one alphanumeric
      *> character and four national ones. RELEASE has the number
      *> of its bytes in L, and RETURN sets L to that number and
      *> gives the record back whole.
      *> A compiler that counts characters sets L to 5 in the
      *> RETURN, where a national character has more bytes than
      *> one, and prints OTHER SIZE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SVB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "s02svbs.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           DEPENDING ON L.
       01  SW-REC.
           05  SW-KEY PIC X.
           05  FILLER PIC N(4).
       WORKING-STORAGE SECTION.
       01  L PIC 9(3).
       01  W-REC.
           05  FILLER PIC X VALUE "A".
           05  FILLER PIC N(4) VALUE N"BCDE".
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SW ON ASCENDING KEY SW-KEY
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           STOP RUN.
       IN-P.
           MOVE W-REC TO SW-REC
           MOVE FUNCTION BYTE-LENGTH (W-REC) TO L
           RELEASE SW-REC.
       OUT-P.
           MOVE 0 TO L
           MOVE SPACES TO SW-REC
           RETURN SW AT END DISPLAY "NO RECORD" END-RETURN
           IF L = FUNCTION BYTE-LENGTH (W-REC)
               DISPLAY "SIZE IN BYTES"
           ELSE
               DISPLAY "OTHER SIZE"
           END-IF
           IF SW-REC = W-REC
               DISPLAY "RECORD WHOLE"
           ELSE
               DISPLAY "RECORD CUT"
           END-IF.
