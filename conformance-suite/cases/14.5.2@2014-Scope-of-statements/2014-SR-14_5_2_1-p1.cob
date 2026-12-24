      *>--- conformance-case
      *> id: 2014-SR-14_5_2_1-p1
      *> rules: [2014-SR-14.5.2.1-p1]
      *> accept: [2014]
      *> requires: [2014-A.3-25, 2014-A.3-26, 2014-A.3-29, 2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.5.2.1 p1 (Scope of statements). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEST1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "SC1.TMP" FILE STATUS FS2.
           SELECT XPF ASSIGN TO "SC2.TMP".
           SELECT SW ASSIGN TO "SC4.TMP".
           SELECT XRF ASSIGN TO "SC3.TMP" ORGANIZATION RELATIVE
               ACCESS DYNAMIC RELATIVE KEY RK FILE STATUS FS.
       DATA DIVISION.
       FILE SECTION.
       FD SF.
       01 SFR PIC X.
       FD XPF LINAGE 60 LINES FOOTING 58.
       01 PR PIC X.
       FD XRF.
       01 RR PIC X.
       SD SW.
       01 SR PIC X.
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 FS PIC XX.
       01 FS2 PIC XX.
       01 N PIC 9.
       01 K PIC 99 VALUE 0.
       01 E PIC 9.
       01 F PIC X.
       01 G PIC X.
       01 Z1 PIC X.
       01 Z2 PIC X(6).
       01 W3 PIC X(10) VALUE "ABCDEFGHIJ".
       01 TV VALUE "ABC".
          05 TE PIC X OCCURS 3 ASCENDING KEY IS TE INDEXED BY TX.
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT SF CLOSE SF OPEN INPUT SF
           OPEN OUTPUT XRF CLOSE XRF OPEN I-O XRF
           OPEN OUTPUT XPF.
           MOVE 9 TO RK.
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   ADD 1 TO N
                   ON SIZE ERROR DISPLAY "00A BAD"
                   END-ADD
                   DISPLAY "00A BAD2"
               NOT ON OVERFLOW DISPLAY "00A OK"
           END-STRING
           DISPLAY "00A AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   ADD 1 TO N
                   NOT ON SIZE ERROR DISPLAY "00B BAD"
                   END-ADD
                   DISPLAY "00B BAD2"
               NOT ON OVERFLOW DISPLAY "00B OK"
           END-STRING
           DISPLAY "00B AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   SUBTRACT 1 FROM N
                   ON SIZE ERROR DISPLAY "01A BAD"
                   END-SUBTRACT
                   DISPLAY "01A BAD2"
               NOT ON OVERFLOW DISPLAY "01A OK"
           END-STRING
           DISPLAY "01A AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   SUBTRACT 1 FROM N
                   NOT ON SIZE ERROR DISPLAY "01B BAD"
                   END-SUBTRACT
                   DISPLAY "01B BAD2"
               NOT ON OVERFLOW DISPLAY "01B OK"
           END-STRING
           DISPLAY "01B AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   MULTIPLY 1 BY N
                   ON SIZE ERROR DISPLAY "02A BAD"
                   END-MULTIPLY
                   DISPLAY "02A BAD2"
               NOT ON OVERFLOW DISPLAY "02A OK"
           END-STRING
           DISPLAY "02A AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   MULTIPLY 1 BY N
                   NOT ON SIZE ERROR DISPLAY "02B BAD"
                   END-MULTIPLY
                   DISPLAY "02B BAD2"
               NOT ON OVERFLOW DISPLAY "02B OK"
           END-STRING
           DISPLAY "02B AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   DIVIDE 0 INTO N
                   ON SIZE ERROR DISPLAY "03A BAD"
                   END-DIVIDE
                   DISPLAY "03A BAD2"
               NOT ON OVERFLOW DISPLAY "03A OK"
           END-STRING
           DISPLAY "03A AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   DIVIDE 0 INTO N
                   NOT ON SIZE ERROR DISPLAY "03B BAD"
                   END-DIVIDE
                   DISPLAY "03B BAD2"
               NOT ON OVERFLOW DISPLAY "03B OK"
           END-STRING
           DISPLAY "03B AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   COMPUTE N = 99
                   ON SIZE ERROR DISPLAY "04A BAD"
                   END-COMPUTE
                   DISPLAY "04A BAD2"
               NOT ON OVERFLOW DISPLAY "04A OK"
           END-STRING
           DISPLAY "04A AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   COMPUTE N = 99
                   NOT ON SIZE ERROR DISPLAY "04B BAD"
                   END-COMPUTE
                   DISPLAY "04B BAD2"
               NOT ON OVERFLOW DISPLAY "04B OK"
           END-STRING
           DISPLAY "04B AFTER".
           COMPUTE N = 1
               ON SIZE ERROR
                   STRING "ABC" DELIMITED BY SIZE INTO Z1
                   ON OVERFLOW DISPLAY "05A BAD"
                   END-STRING
                   DISPLAY "05A BAD2"
               NOT ON SIZE ERROR DISPLAY "05A OK"
           END-COMPUTE
           DISPLAY "05A AFTER".
           COMPUTE N = 1
               ON SIZE ERROR
                   STRING "ABC" DELIMITED BY SIZE INTO Z1
                   NOT ON OVERFLOW DISPLAY "05B BAD"
                   END-STRING
                   DISPLAY "05B BAD2"
               NOT ON SIZE ERROR DISPLAY "05B OK"
           END-COMPUTE
           DISPLAY "05B AFTER".
           COMPUTE N = 1
               ON SIZE ERROR
                   UNSTRING W3 INTO Z1 Z2
                   ON OVERFLOW DISPLAY "06A BAD"
                   END-UNSTRING
                   DISPLAY "06A BAD2"
               NOT ON SIZE ERROR DISPLAY "06A OK"
           END-COMPUTE
           DISPLAY "06A AFTER".
           COMPUTE N = 1
               ON SIZE ERROR
                   UNSTRING W3 INTO Z1 Z2
                   NOT ON OVERFLOW DISPLAY "06B BAD"
                   END-UNSTRING
                   DISPLAY "06B BAD2"
               NOT ON SIZE ERROR DISPLAY "06B OK"
           END-COMPUTE
           DISPLAY "06B AFTER".
           COMPUTE N = 1
               ON SIZE ERROR
                   CALL "NOSUCH"
                   ON EXCEPTION DISPLAY "07A BAD"
                   END-CALL
                   DISPLAY "07A BAD2"
               NOT ON SIZE ERROR DISPLAY "07A OK"
           END-COMPUTE
           DISPLAY "07A AFTER".
           COMPUTE N = 1
               ON SIZE ERROR
                   CALL "NOSUCH"
                   NOT ON EXCEPTION DISPLAY "07B BAD"
                   END-CALL
                   DISPLAY "07B BAD2"
               NOT ON SIZE ERROR DISPLAY "07B OK"
           END-COMPUTE
           DISPLAY "07B AFTER".
           COMPUTE N = 1
               ON SIZE ERROR
                   READ SF
                   AT END DISPLAY "08A BAD"
                   END-READ
                   DISPLAY "08A BAD2"
               NOT ON SIZE ERROR DISPLAY "08A OK"
           END-COMPUTE
           DISPLAY "08A AFTER".
           COMPUTE N = 1
               ON SIZE ERROR
                   READ SF
                   NOT AT END DISPLAY "08B BAD"
                   END-READ
                   DISPLAY "08B BAD2"
               NOT ON SIZE ERROR DISPLAY "08B OK"
           END-COMPUTE
           DISPLAY "08B AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   READ XRF
                   INVALID KEY DISPLAY "09A BAD"
                   END-READ
                   DISPLAY "09A BAD2"
               NOT ON OVERFLOW DISPLAY "09A OK"
           END-STRING
           DISPLAY "09A AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   READ XRF
                   NOT INVALID KEY DISPLAY "09B BAD"
                   END-READ
                   DISPLAY "09B BAD2"
               NOT ON OVERFLOW DISPLAY "09B OK"
           END-STRING
           DISPLAY "09B AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   WRITE RR
                   INVALID KEY DISPLAY "10A BAD"
                   END-WRITE
                   DISPLAY "10A BAD2"
               NOT ON OVERFLOW DISPLAY "10A OK"
           END-STRING
           DISPLAY "10A AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   WRITE RR
                   NOT INVALID KEY DISPLAY "10B BAD"
                   END-WRITE
                   DISPLAY "10B BAD2"
               NOT ON OVERFLOW DISPLAY "10B OK"
           END-STRING
           DISPLAY "10B AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   REWRITE RR
                   INVALID KEY DISPLAY "11A BAD"
                   END-REWRITE
                   DISPLAY "11A BAD2"
               NOT ON OVERFLOW DISPLAY "11A OK"
           END-STRING
           DISPLAY "11A AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   REWRITE RR
                   NOT INVALID KEY DISPLAY "11B BAD"
                   END-REWRITE
                   DISPLAY "11B BAD2"
               NOT ON OVERFLOW DISPLAY "11B OK"
           END-STRING
           DISPLAY "11B AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   DELETE XRF RECORD
                   INVALID KEY DISPLAY "12A BAD"
                   END-DELETE
                   DISPLAY "12A BAD2"
               NOT ON OVERFLOW DISPLAY "12A OK"
           END-STRING
           DISPLAY "12A AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   DELETE XRF RECORD
                   NOT INVALID KEY DISPLAY "12B BAD"
                   END-DELETE
                   DISPLAY "12B BAD2"
               NOT ON OVERFLOW DISPLAY "12B OK"
           END-STRING
           DISPLAY "12B AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   START XRF KEY IS EQUAL TO RK
                   INVALID KEY DISPLAY "13A BAD"
                   END-START
                   DISPLAY "13A BAD2"
               NOT ON OVERFLOW DISPLAY "13A OK"
           END-STRING
           DISPLAY "13A AFTER".
           STRING "Q" DELIMITED BY SIZE INTO Z2
               ON OVERFLOW
                   START XRF KEY IS EQUAL TO RK
                   NOT INVALID KEY DISPLAY "13B BAD"
                   END-START
                   DISPLAY "13B BAD2"
               NOT ON OVERFLOW DISPLAY "13B OK"
           END-STRING
           DISPLAY "13B AFTER".
           COMPUTE N = 1
               ON SIZE ERROR
                   WRITE PR
                   AT END-OF-PAGE DISPLAY "14A BAD"
                   END-WRITE
                   DISPLAY "14A BAD2"
               NOT ON SIZE ERROR DISPLAY "14A OK"
           END-COMPUTE
           DISPLAY "14A AFTER".
           COMPUTE N = 1
               ON SIZE ERROR
                   WRITE PR
                   NOT AT END-OF-PAGE DISPLAY "14B BAD"
                   END-WRITE
                   DISPLAY "14B BAD2"
               NOT ON SIZE ERROR DISPLAY "14B OK"
           END-COMPUTE
           DISPLAY "14B AFTER".
           COMPUTE N = 1
               ON SIZE ERROR
                   EVALUATE N
                   WHEN 1 DISPLAY "15A BAD"
                   END-EVALUATE
                   DISPLAY "15A BAD2"
               NOT ON SIZE ERROR DISPLAY "15A OK"
           END-COMPUTE
           DISPLAY "15A AFTER".
           COMPUTE N = 1
               ON SIZE ERROR
                   IF N = 1
                    DISPLAY "16A BAD"
                   END-IF
                   DISPLAY "16A BAD2"
               NOT ON SIZE ERROR DISPLAY "16A OK"
           END-COMPUTE
           DISPLAY "16A AFTER".
           COMPUTE N = 1
               ON SIZE ERROR
                   SEARCH TE
                   WHEN TE (TX) = "B" DISPLAY "17A BAD"
                   END-SEARCH
                   DISPLAY "17A BAD2"
               NOT ON SIZE ERROR DISPLAY "17A OK"
           END-COMPUTE
           DISPLAY "17A AFTER".
           COMPUTE N = 1
               ON SIZE ERROR
                   SEARCH TE
                   AT END DISPLAY "X" 
                     WHEN TE (TX) = "C" DISPLAY "17B BAD"
                   END-SEARCH
                   DISPLAY "17B BAD2"
               NOT ON SIZE ERROR DISPLAY "17B OK"
           END-COMPUTE
           DISPLAY "17B AFTER".
           MOVE 1 TO N.
           ADD 1 TO N
               ON SIZE ERROR ADD 1 TO N 
                   ON SIZE ERROR DISPLAY "BAD" END-ADD
               NOT ON SIZE ERROR DISPLAY "S-ADD"
           END-ADD DISPLAY "T-ADD".
           MOVE 1 TO N.
           SUBTRACT 1 FROM N
               ON SIZE ERROR SUBTRACT 1 FROM N 
                   ON SIZE ERROR DISPLAY "BAD" END-SUBTRACT
               NOT ON SIZE ERROR DISPLAY "S-SUBTRACT"
           END-SUBTRACT DISPLAY "T-SUBTRACT".
           MOVE 1 TO N.
           MULTIPLY 1 BY N
               ON SIZE ERROR MULTIPLY 1 BY N 
                   ON SIZE ERROR DISPLAY "BAD" END-MULTIPLY
               NOT ON SIZE ERROR DISPLAY "S-MULTIPLY"
           END-MULTIPLY DISPLAY "T-MULTIPLY".
           MOVE 1 TO N.
           DIVIDE 0 INTO N
               ON SIZE ERROR DIVIDE 0 INTO N 
                   ON SIZE ERROR DISPLAY "BAD" END-DIVIDE
               NOT ON SIZE ERROR DISPLAY "S-DIVIDE"
           END-DIVIDE DISPLAY "T-DIVIDE".
           MOVE 1 TO N.
           COMPUTE N = 99
               ON SIZE ERROR COMPUTE N = 99 
                   ON SIZE ERROR DISPLAY "BAD" END-COMPUTE
               NOT ON SIZE ERROR DISPLAY "S-COMPUTE"
           END-COMPUTE DISPLAY "T-COMPUTE".
           MOVE 1 TO N.
           STRING "ABC" DELIMITED BY SIZE INTO Z1
               ON OVERFLOW STRING "ABC" DELIMITED BY SIZE INTO Z1 
                   ON OVERFLOW DISPLAY "BAD" END-STRING
               NOT ON OVERFLOW DISPLAY "S-STRING"
           END-STRING DISPLAY "T-STRING".
           MOVE 1 TO N.
           UNSTRING W3 INTO Z1 Z2
               ON OVERFLOW UNSTRING W3 INTO Z1 Z2 
                   ON OVERFLOW DISPLAY "BAD" END-UNSTRING
               NOT ON OVERFLOW DISPLAY "S-UNSTRING"
           END-UNSTRING DISPLAY "T-UNSTRING".
           STOP RUN.
