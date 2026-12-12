      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XI_4_3_4-5
      *> rules: [1985-GR-XI.4.3.4-5]
      *> accept: [85]
      *>---
      *> §1985:XI.4.3.4 GR5 (THE RETURN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETINTO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO SORTWK.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SR-A            PIC X(5).
       01  SR-B.
           05  SR-KEY      PIC X(3).
           05  SR-REST     PIC X(2).
       WORKING-STORAGE SECTION.
       01  WS-REC          PIC X(5).
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SR-KEY
               INPUT PROCEDURE IS IN-SEC
               OUTPUT PROCEDURE IS OUT-SEC.
           EXIT PROGRAM.
       IN-SEC SECTION.
       IN-PARA.
           MOVE "BBB22" TO SR-A.
           RELEASE SR-A.
           MOVE "AAA11" TO SR-A.
           RELEASE SR-A.
       OUT-SEC SECTION.
       OUT-PARA.
           RETURN SORT-FILE INTO WS-REC
               AT END DISPLAY "NO RECORD 1".
           DISPLAY WS-REC.
           RETURN SORT-FILE INTO WS-REC
               AT END DISPLAY "NO RECORD 2".
           DISPLAY WS-REC.
           RETURN SORT-FILE INTO WS-REC
               AT END DISPLAY "END".
       END PROGRAM RETINTO.
      *>--- test
      *> id: pb5352-return-into-cites-1985
      *> rules: [1985-GR-XI.4.3.4-5]
      *> portable: unverified
      *>---
      *> kb/Work PB5352: the refusal names the rule in force at 85.
      *> §1985:XI.4.3.4 GR5: "The INTO phrase may be specified in a
      *> RETURN statement: a. If only one record description is
      *> subordinate to the sort-merge file description entry, or b.
      *> If all record-names associated with file-name-1 and the data
      *> item referenced by identifier-1 describe a group item or an
      *> elementary alphanumeric item." SF has two records and S-NUM
      *> is numeric: COBOL1994, citing GR5 of the sort-merge module.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5352R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB5352R.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  S-REC.
           05 S-K PIC X(6).
       01  S-NUM PIC 9(6).
       WORKING-STORAGE SECTION.
       01  WS-RECV PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SF ASCENDING S-K
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           STOP RUN.
       FEED.
           MOVE "1ONE  " TO S-REC.
           RELEASE S-REC.
       DRAIN.
           RETURN SF INTO WS-RECV AT END CONTINUE END-RETURN.
           STOP RUN.
