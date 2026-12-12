      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XI_4_4_2
      *> rules: [1985-FMT-XI.4.4.2]
      *> accept: [85]
      *>---
      *> §1985:XI.4.4.2 (THE SORT STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTDUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05  SR-KEY  PIC 9.
           05  SR-TAG  PIC X.
       WORKING-STORAGE SECTION.
       01  WS-DATA  PIC X(8) VALUE "2A1B2C1D".
       01  WS-TAB REDEFINES WS-DATA.
           05  WS-ENT  PIC X(2) OCCURS 4 TIMES.
       01  WS-I    PIC 9.
       01  WS-EOF  PIC X VALUE "N".
       01  SR-KEY-E PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SR-KEY
               WITH DUPLICATES IN ORDER
               INPUT PROCEDURE IS IN-SEC
               OUTPUT PROCEDURE IS OUT-SEC.
           EXIT PROGRAM.
       IN-SEC SECTION.
       IN-PARA.
           PERFORM REL-PARA VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4.
           GO TO IN-EXIT.
       REL-PARA.
           MOVE WS-ENT (WS-I) TO SORT-REC.
           RELEASE SORT-REC.
       IN-EXIT.
           EXIT.
       OUT-SEC SECTION.
       OUT-PARA.
           PERFORM RET-PARA UNTIL WS-EOF = "Y".
           GO TO OUT-EXIT.
       RET-PARA.
           RETURN SORT-FILE AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "N"
           MOVE SR-KEY TO SR-KEY-E
           DISPLAY SR-KEY-E SR-TAG.
       OUT-EXIT.
           EXIT.
       END PROGRAM SRTDUP.
      *>--- test
      *> id: g85_bf33_01
      *> rules: [1985-GR-XI.4.4.4-1, 1985-GR-XI.4.4.4-13]
      *> accept: [85]
      *>---
      *> §1985:XI.4.4.4 GR1 - a short USING record is space filled on
      *> the right when released to a fixed length SD (lines U-).
      *> §1985:XI.4.4.4 GR13 - a short SD record is space filled on the
      *> right when returned to a fixed length GIVING file (lines G-).
      *> Short records come from RECORD IS VARYING ... DEPENDING ON:
      *> §1985:VII.3.8.4 GR10 a. sizes each WRITE and RELEASE by the
      *> DEPENDING ON item (§1985:XI.3.2.4 GR2 makes the SD RECORD
      *> clause that of Sequential I-O). §1985:VII.3.8.4 GR3: RECORD
      *> CONTAINS 6 CHARACTERS is fixed length. The Q, Z and Y filler
      *> past each DEPENDING ON size is never written or released.
      *> The U leg moves ALL "X" to the SD record area before each
      *> RETURN, so a RETURN that does not deliver a space filled
      *> 6-character record shows X (or low-values) after it. The G
      *> leg fails if a short GIVING record is not space filled: the
      *> fixed length readback then shifts the next record.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3301.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VIN ASSIGN TO "bf3301v.dat".
           SELECT GFX ASSIGN TO "bf3301g.dat".
           SELECT SFX ASSIGN TO "bf3301f.tmp".
           SELECT SVR ASSIGN TO "bf3301s.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  VIN
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON W-LEN.
       01  VIN-REC PIC X(6).
       FD  GFX
           RECORD CONTAINS 6 CHARACTERS.
       01  GFX-REC PIC X(6).
       SD  SFX
           RECORD CONTAINS 6 CHARACTERS.
       01  SFX-REC.
           05  SFX-K PIC X.
           05  SFX-T PIC X(5).
       SD  SVR
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON W-SLEN.
       01  SVR-REC.
           05  SVR-K PIC X.
           05  SVR-T PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-LEN PIC 9.
       01  W-SLEN PIC 9.
       01  W-EOF PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VIN.
           MOVE "B123QQ" TO VIN-REC.
           MOVE 4 TO W-LEN.
           WRITE VIN-REC.
           MOVE "A1QQQQ" TO VIN-REC.
           MOVE 2 TO W-LEN.
           WRITE VIN-REC.
           MOVE "C12345" TO VIN-REC.
           MOVE 6 TO W-LEN.
           WRITE VIN-REC.
           CLOSE VIN.
           SORT SFX ON ASCENDING KEY SFX-K
               USING VIN
               OUTPUT PROCEDURE IS SHOW-U.
           SORT SVR ON ASCENDING KEY SVR-K
               INPUT PROCEDURE IS REL-V
               GIVING GFX.
           OPEN INPUT GFX.
           MOVE "N" TO W-EOF.
           PERFORM UNTIL W-EOF = "Y"
               READ GFX
                   AT END MOVE "Y" TO W-EOF
                   NOT AT END DISPLAY "G-[" GFX-REC "]"
               END-READ
           END-PERFORM.
           CLOSE GFX.
           EXIT PROGRAM.
       SHOW-U.
           MOVE "N" TO W-EOF.
           PERFORM UNTIL W-EOF = "Y"
               MOVE ALL "X" TO SFX-REC
               RETURN SFX
                   AT END MOVE "Y" TO W-EOF
                   NOT AT END DISPLAY "U-[" SFX-REC "]"
               END-RETURN
           END-PERFORM.
       REL-V.
           MOVE "B9ZZZZ" TO SVR-REC.
           MOVE 3 TO W-SLEN.
           RELEASE SVR-REC.
           MOVE "A7YYYY" TO SVR-REC.
           MOVE 2 TO W-SLEN.
           RELEASE SVR-REC.
           MOVE "C65432" TO SVR-REC.
           MOVE 6 TO W-SLEN.
           RELEASE SVR-REC.
       END PROGRAM G85BF3301.
