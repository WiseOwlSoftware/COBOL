      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XI_4_1_4-8
      *> rules: [1985-GR-XI.4.1.4-8]
      *> accept: [85]
      *>---
      *> §1985:XI.4.1.4 GR8 (THE MERGE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO DISK1.
           SELECT IN2 ASSIGN TO DISK2.
           SELECT WRK ASSIGN TO DISK3.
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(3).
       FD  IN2.
       01  IN2-REC PIC X(3).
       SD  WRK.
       01  WRK-REC.
           05  WRK-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-CTL SECTION.
       M1.
           OPEN OUTPUT IN1.
           MOVE "AAA" TO IN1-REC.
           WRITE IN1-REC.
           MOVE "CCC" TO IN1-REC.
           WRITE IN1-REC.
           CLOSE IN1.
           OPEN OUTPUT IN2.
           MOVE "BBB" TO IN2-REC.
           WRITE IN2-REC.
           MOVE "DDD" TO IN2-REC.
           WRITE IN2-REC.
           CLOSE IN2.
           MERGE WRK ON ASCENDING KEY WRK-KEY
               USING IN1 IN2
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "DONE".
           EXIT PROGRAM.
       OUT-PROC SECTION.
       O1.
           PERFORM GET-REC.
           IF EOF-FLAG = "N"
               DISPLAY WRK-KEY
               GO TO O1.
       HELPERS SECTION.
       GET-REC.
           RETURN WRK AT END MOVE "Y" TO EOF-FLAG.
       END PROGRAM MRGTST.
      *>--- test
      *> id: w85_pb3511_sort_merge_procedure_ends_at_last_paragraph
      *> rules: [1985-GR-XI.4.1.4-9, 1985-GR-XI.4.4.4-11, 1985-GR-XI.4.4.4-8]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   pb3511_sort_merge_procedure_ends_at_last_paragraph,
      *>   whose rows are the later editions' successors of the
      *>   1985 rows named in `rules`.
      *>   §1985:XI.4.1.4 GR9 "If an output procedure is
      *>     specified, control passes to it during execution of
      *>     the"
      *>   §1985:XI.4.4.4 GR11 "If an output procedure is
      *>     specified, control passes to it after the file
      *>     referenced"
      *>   §1985:XI.4.4.4 GR8 "If an input procedure is specified,
      *>     control is passed to the input procedure before"
      *> PB3511 - a SORT or MERGE input or output procedure, or a
      *>   PERFORM, whose range ENDS at the last paragraph of the source
      *>   element COMPLETES there: control passes the return mechanism
      *>   after that paragraph and resumes after the controlling
      *>   statement. It is not the implicit GOBACK of running off the
      *>   element (the companion cases
      *>   pb3511_implicit_goback_sort_output_procedure and
      *>   pb3511_implicit_goback_sort_merge_called_program).
      *> cite.py --check 14.6.3 "If a procedure is being executed under
      *>   control of another COBOL statement such as PERFORM, USE,
      *>   SORT, and MERGE, and the procedure is the last procedure in
      *>   the range of the controlling statement" -> OK  14.6.3 1)
      *> cite.py --check 14.9.40.4 "The compiler inserts a return
      *>   mechanism after the last statement in the input procedure"
      *>   -> OK  14.9.40.4 11)
      *> cite.py --check 14.9.40.4 "The compiler inserts a return
      *>   mechanism after the last statement in the output procedure"
      *>   -> OK  14.9.40.4 14)
      *> cite.py --check 14.9.24.4 "The compiler inserts a return
      *>   mechanism after the last statement in the output procedure"
      *>   -> OK  14.9.24.4 9)
      *> cite.py --check 14.9.40.4 "The range includes all statements
      *>   that are executed as the result of a transfer of control in
      *>   the range of the output procedure" -> OK  14.9.40.4 13)
      *> Derivation: every procedure ends at LAST-EXIT, the last
      *>   paragraph, and reaches it by GO TO from inside its own range
      *>   (the common-exit idiom), so the return mechanism after
      *>   LAST-EXIT is reached each time.
      *>   SORT-OUT  output procedure RET-SA THRU LAST-EXIT returns AAA
      *>             then BBB (ASCENDING), N=2, then the SORT resumes.
      *>   SORT-IN   input procedure REL-SA THRU LAST-EXIT releases XXX,
      *>             ZZZ, YYY; the sort runs (DESCENDING) and the output
      *>             procedure returns ZZZ YYY XXX, N=3.
      *>   MERGE-OUT output procedure RET-MA THRU LAST-EXIT returns AAA
      *>             BBB CCC from M1 (AAA, CCC) and M2 (BBB), N=3.
      *>   PERFORM-LAST  PERFORM LAST-EXIT (14.9.28.4 GR5) returns.
      *> How it can fail: a dispatcher that reads the completion of a
      *>   range ending at the element's last paragraph as running off
      *>   the element executes the implicit GOBACK there, and the run
      *>   ends after the first SORT with nothing displayed.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3511SL85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SA ASSIGN TO "pb3511sla.tmp".
           SELECT MA ASSIGN TO "pb3511slb.tmp".
           SELECT M1 ASSIGN TO "pb3511sl1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT M2 ASSIGN TO "pb3511sl2.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD  SA.
       01  SA-REC.
           05 SA-K PIC X(3).
       SD  MA.
       01  MA-REC.
           05 MA-K PIC X(3).
       FD  M1.
       01  M1-REC PIC X(3).
       FD  M2.
       01  M2-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  KEYS PIC X(9) VALUE SPACES.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SA ON ASCENDING KEY SA-K
               INPUT PROCEDURE IS GEN-SA
               OUTPUT PROCEDURE IS RET-SA THRU LAST-EXIT
           MOVE N TO N-E
           DISPLAY "SORT-OUT " N-E " " KEYS
           MOVE 0 TO N
           MOVE SPACES TO KEYS
           SORT SA ON DESCENDING KEY SA-K
               INPUT PROCEDURE IS REL-SA THRU LAST-EXIT
               OUTPUT PROCEDURE IS RET-SA THRU LAST-EXIT
           MOVE N TO N-E
           DISPLAY "SORT-IN " N-E " " KEYS
           OPEN OUTPUT M1 M2
           MOVE "AAA" TO M1-REC
           WRITE M1-REC
           MOVE "CCC" TO M1-REC
           WRITE M1-REC
           MOVE "BBB" TO M2-REC
           WRITE M2-REC
           CLOSE M1 M2
           MOVE 0 TO N
           MOVE SPACES TO KEYS
           MERGE MA ON ASCENDING KEY MA-K
               USING M1 M2
               OUTPUT PROCEDURE IS RET-MA THRU LAST-EXIT
           MOVE N TO N-E
           DISPLAY "MERGE-OUT " N-E " " KEYS
           MOVE 0 TO N
           PERFORM LAST-EXIT
           MOVE N TO N-E
           DISPLAY "PERFORM-LAST " N-E
           EXIT PROGRAM.
       GEN-SA.
           MOVE "BBB" TO SA-K
           RELEASE SA-REC
           MOVE "AAA" TO SA-K
           RELEASE SA-REC.
       RET-SA.
           RETURN SA AT END GO TO LAST-EXIT END-RETURN
           ADD 1 TO N
           MOVE SA-K TO KEYS(N * 3 - 2:3)
           GO TO RET-SA.
       RET-MA.
           RETURN MA AT END GO TO LAST-EXIT END-RETURN
           ADD 1 TO N
           MOVE MA-K TO KEYS(N * 3 - 2:3)
           GO TO RET-MA.
       REL-SA.
           MOVE "XXX" TO SA-K
           RELEASE SA-REC
           MOVE "ZZZ" TO SA-K
           RELEASE SA-REC
           MOVE "YYY" TO SA-K
           RELEASE SA-REC
           GO TO LAST-EXIT.
       LAST-EXIT.
           ADD 0 TO N.
       END PROGRAM PB3511SL85.
      *>--- test
      *> id: 1985-SR-XI_4_1_3-1
      *> rules: [1985-SR-XI.4.1.3-1]
      *> portable: unverified
      *>---
      *> §1985:XI.4.1.3 SR1 (THE MERGE STATEMENT). A refusal: the rule
      *> forbids line 26 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2700 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGDCL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "IN1".
           SELECT IN2 ASSIGN TO "IN2".
           SELECT OUT1 ASSIGN TO "OUT1".
           SELECT SW ASSIGN TO "SW".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(10).
       FD  IN2.
       01  IN2-REC PIC X(10).
       FD  OUT1.
       01  OUT1-REC PIC X(10).
       SD  SW.
       01  SW-REC.
           05  SK PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUT1.
       ERR-PARA.
           MERGE SW ON ASCENDING KEY SK USING IN1 IN2 GIVING OUT1.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XI_4_1_3-5
      *> rules: [1985-SR-XI.4.1.3-5]
      *> portable: unverified
      *>---
      *> §1985:XI.4.1.3 SR5 (THE MERGE STATEMENT). A refusal: the rule
      *> forbids line 23 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGSR5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "IN1".
           SELECT IN2 ASSIGN TO "IN2".
           SELECT OUT1 ASSIGN TO "OUT1".
           SELECT MW ASSIGN TO "MW".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(10).
       SD  IN2.
       01  IN2-REC PIC X(10).
       FD  OUT1.
       01  OUT1-REC PIC X(10).
       SD  MW.
       01  MW-REC.
           05 MW-KEY PIC X(10).
       PROCEDURE DIVISION.
       P1.
           MERGE MW ASCENDING MW-KEY USING IN1 IN2 GIVING OUT1.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XI_4_1_3-6
      *> rules: [1985-SR-XI.4.1.3-6]
      *> portable: unverified
      *>---
      *> §1985:XI.4.1.3 SR6 (THE MERGE STATEMENT). A refusal: the rule
      *> forbids line 28 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6815 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 draft triage
      *> (witnesses-85k): a draft that still mismatched in rerun-85g,
      *> corrected from the rule's text and run to MATCH by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGMFR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "IN1".
           SELECT IN2 ASSIGN TO "IN2".
           SELECT OUT1 ASSIGN TO "OUT1".
           SELECT EXTRA ASSIGN TO "EXTRA".
           SELECT SW ASSIGN TO "SW".
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS IN1 IN2.
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(10).
       FD  IN2.
       01  IN2-REC PIC X(10).
       FD  OUT1.
       01  OUT1-REC PIC X(10).
       FD  EXTRA.
       01  EXTRA-REC PIC X(10).
       SD  SW.
       01  SW-REC.
           05  SW-KEY PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MERGE SW ON ASCENDING KEY SW-KEY USING IN1 IN2
               GIVING OUT1.
           STOP RUN.
