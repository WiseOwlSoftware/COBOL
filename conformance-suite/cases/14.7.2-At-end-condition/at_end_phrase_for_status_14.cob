      *>--- conformance-case
      *> id: at_end_phrase_for_status_14
      *> rules: [GR-14.7.2-p1, 2014-GR-14.7.1-p1, 2002-GR-14.6.1-p1,
      *>    2002-GR-14.5.12.1.5-T14.25, 2014-GR-14.6.12.1.5-T14.35,
      *>    GR-14.6.13.1.6-T13.49]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.7.2 (§2014:14.7.1, §2002:14.6.1): "For other files,
      *> the at end condition exists when the first character of the
      *> I-O status value for the associated file connector is a '1'."
      *> The file has ten records and the relative key item one digit,
      *> so the tenth READ gives status 14, not 10. The AT END phrase
      *> is executed and the NOT AT END phrase is not. Fails if the
      *> phrase belongs to status 10 only.
      *> The table of exception-names gives EC-I-O-AT-END for "I-O
      *> status "1x"", so 14 raises it as 10 does: the last exception
      *> status is blank after nine successful READs and
      *> EC-I-O-AT-END after the tenth. Fails if the name is chosen on
      *> the whole status 10.
       >>TURN EC-I-O-AT-END CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ATEND14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-F ASSIGN TO "atend14.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
           SELECT IN-F ASSIGN TO "atend14.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD OUT-F.
       01 OUT-REC PIC X(4).
       FD IN-F.
       01 IN-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       01 WS-KEY PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT OUT-F
           PERFORM 10 TIMES
               MOVE "RECD" TO OUT-REC
               WRITE OUT-REC
           END-PERFORM
           CLOSE OUT-F
           OPEN INPUT IN-F
           PERFORM 9 TIMES
               READ IN-F
                   AT END DISPLAY "TOO EARLY"
               END-READ
           END-PERFORM
           DISPLAY "NINE [" FUNCTION EXCEPTION-STATUS "]"
           READ IN-F
               AT END DISPLAY "AT END " WS-ST
               NOT AT END DISPLAY "NOT AT END " WS-ST
           END-READ
           DISPLAY "TEN [" FUNCTION EXCEPTION-STATUS "]"
           CLOSE IN-F
           STOP RUN.
