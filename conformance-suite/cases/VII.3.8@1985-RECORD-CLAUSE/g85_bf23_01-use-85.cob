      *>--- conformance-case
      *> id: g85_bf23_01-use-85
      *> rules: [1985-GR-VII.3.8.4-7, GR-13.18.43.4-10,
      *>    2014-GR-13.18.43.3-10]
      *> accept: {from: 85}
      *> requires: [A.3-34]
      *> source-format: fixed
      *>---
      *> WRITE V-FIRST with LEN 12 sends four characters past the end of
      *> V-FIRST: their content is undefined from COBOL 2002
      *> (§2002:14.8.47.3 GR12), so the first eight characters of each
      *> record are shown.
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.3.8.4 GR7: "the maximum number of character
      *> positions to be contained in any record of the file is equal
      *> to the greatest number of character positions described for
      *> a record in that file"
      *> §1985:VII.3.8.4 GR10: "the output statement is unsuccessful"
      *> With no integer-3 the maximum record size is the greatest
      *> number of positions described for a record, here 12: records
      *> of 12, 10 and 8 are written, a record of 13 is refused 44.
      *> Sibling of the withdrawn g85_bf23_01 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2301U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FV ASSIGN TO "g85bf2301u.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-V.
       DATA DIVISION.
       FILE SECTION.
       FD  FV
           RECORD IS VARYING IN SIZE DEPENDING ON LEN.
       01  V-FIRST  PIC X(8).
       01  V-SECOND PIC X(12).
       01  V-THIRD  PIC X(10).
       WORKING-STORAGE SECTION.
       01  LEN  PIC 99.
       01  ST-V PIC XX.
       01  EOF-SW PIC X VALUE "N".
       01  LEN-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FV.
       D1-P.
           DISPLAY "USE " ST-V.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT FV.
           MOVE "ABCDEFGHIJKL" TO V-SECOND.
           MOVE 12 TO LEN.
           WRITE V-SECOND.
           DISPLAY "W12=" ST-V.
           MOVE "0123456789XX" TO V-SECOND.
           MOVE 10 TO LEN.
           WRITE V-SECOND.
           DISPLAY "W10=" ST-V.
           MOVE "abcdefgh" TO V-FIRST.
           MOVE 8 TO LEN.
           WRITE V-FIRST.
           DISPLAY "W08=" ST-V.
           MOVE "ABCDEFGHIJKL" TO V-SECOND.
           MOVE "abcdefgh" TO V-FIRST.
           MOVE 12 TO LEN.
           WRITE V-FIRST.
           DISPLAY "WF12=" ST-V.
           CLOSE FV.
           OPEN INPUT FV.
           PERFORM READ-ONE 5 TIMES.
           CLOSE FV.
           OPEN EXTEND FV.
           MOVE "MNOPQRSTUVWX" TO V-SECOND.
           MOVE 13 TO LEN.
           WRITE V-SECOND.
           DISPLAY "UNREACHED".
           STOP RUN.
       READ-ONE.
           IF EOF-SW = "N"
               READ FV
                   AT END MOVE "Y" TO EOF-SW
                          DISPLAY "END-OF-FILE"
               END-READ
               IF EOF-SW = "N"
                   MOVE LEN TO LEN-E
                   DISPLAY "R" LEN-E "=" V-FIRST
               END-IF
           END-IF.
