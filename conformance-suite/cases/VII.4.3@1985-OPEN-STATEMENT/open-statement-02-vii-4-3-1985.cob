      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_4_3_4-11
      *> rules: [1985-GR-VII.4.3.4-11]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.4 GR11 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENPOS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO DISK
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE
           LABEL RECORDS ARE STANDARD.
       01  SEQ-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE.
           MOVE "RECONE" TO SEQ-REC.
           WRITE SEQ-REC.
           MOVE "RECTWO" TO SEQ-REC.
           WRITE SEQ-REC.
           CLOSE SEQ-FILE.
           OPEN INPUT SEQ-FILE.
           READ SEQ-FILE AT END DISPLAY "EOF".
           DISPLAY SEQ-REC.
           CLOSE SEQ-FILE WITH NO REWIND.
           OPEN INPUT SEQ-FILE.
           READ SEQ-FILE AT END DISPLAY "EOF".
           DISPLAY SEQ-REC.
           READ SEQ-FILE AT END DISPLAY "EOF".
           DISPLAY SEQ-REC.
           CLOSE SEQ-FILE.
           OPEN INPUT SEQ-FILE WITH NO REWIND.
           READ SEQ-FILE AT END DISPLAY "EOF".
           DISPLAY SEQ-REC.
           CLOSE SEQ-FILE.
           EXIT PROGRAM.
       END PROGRAM OPENPOS.
      *>--- test
      *> id: 1985-GR-VII_4_3_4-12
      *> rules: [1985-GR-VII.4.3.4-12]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6897: NOT PORTABLE. "The NO REWIND and REVERSED phrases will be ignored if they do not apply to
      *> the storage medium on which the file resides" (§1985:VII.4.3.4 GR10), and which storage medium the ASSIGN
      *> literal names is the implementor's (§1985:VII.2.3.4 GR3). The READ order REC03 REC02 REC01 below holds only
      *> where REVERSED applies, so a conforming implementation that ignores it reads REC01 REC02 REC03 and no portable
      *> program observes GR12. Withdrawn from the portable suite; row GR12 has no portable witness.
      *> §1985:VII.4.3.4 GR12 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REVTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "REVFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE
           LABEL RECORDS ARE STANDARD.
       01  SEQ-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE.
           MOVE "REC01" TO SEQ-REC.
           WRITE SEQ-REC.
           MOVE "REC02" TO SEQ-REC.
           WRITE SEQ-REC.
           MOVE "REC03" TO SEQ-REC.
           WRITE SEQ-REC.
           CLOSE SEQ-FILE.
           OPEN INPUT SEQ-FILE REVERSED.
           PERFORM READ-PARA UNTIL EOF-FLAG = "Y".
           CLOSE SEQ-FILE.
           EXIT PROGRAM.
       READ-PARA.
           READ SEQ-FILE AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N" DISPLAY SEQ-REC.
       END PROGRAM REVTEST.
      *>--- test
      *> id: w85_l1_open_optional_input_absent
      *> rules: [1985-GR-VII.4.3.4-13, 1985-GR-VIII.4.4.4-9]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1_open_optional_input_absent, whose rows are the later
      *>   editions' successors of the 1985 rows named in `rules`.
      *>   §1985:VII.4.3.4 GR13 "║If a file opened with the INPUT
      *>     phrase is an optional file which is"
      *>   §1985:VIII.4.4.4 GR9 "║If a file opened with the INPUT
      *>     phrase is an optional file which is"
      *> ISO §2023:14.9.27.4 GR13 — "If the file is not present, and the
      *> INPUT phrase is specified in the OPEN statement, and the
      *> OPTIONAL clause is specified in the file control entry for
      *> file-name-1, the file position indicator in the file connector
      *> referenced by file-name-1 is set to indicate that an optional
      *> input file is not present."
      *> The rule sets a STATE, so it is observed through the three
      *> statements the standard defines over that state, on all three
      *> organizations (the rule names none, so it holds for each):
      *>   OPEN itself — §2023:9.1.13.2 GR4a: "For an OPEN statement, it
      *>     is successfully executed but the file is described as
      *>     optional and the physical file is not present" ⇒ '05'.
      *>   a sequential READ — §2023:14.9.30.4 GR21: "If the file position
      *>     indicator indicates that an optional input file is not
      *>     present … the I-O status value … is set to '10', the at
      *>     end condition exists"; also §2023:9.1.13.4 GR1.
      *>   a START — §2023:14.9.41.4 GR5: "If, at the time of the execution
      *>     of the START statement, the file position indicator
      *>     indicates that an optional input file is not present, the
      *>     invalid key condition exists and the execution of the
      *>     START statement is unsuccessful", and §2023:9.1.13.5 GR3b
      *>     names the value: "a START or random READ statement is
      *>     attempted on a file described as optional and the physical
      *>     file is not present" ⇒ '23'.
      *> GR13 vs GR17: the INPUT phrase does NOT create the file — GR17
      *> gives creation to EXTEND and I-O only. Q-AGAIN re-opens the
      *> same file-name and gets '05' a second time; had the first OPEN
      *> created it, §2023:9.1.13.2 GR4a could not apply and the value
      *> would be '00'.
      *> Each observation starts from a fresh OPEN, because §2023:14.9.41.4
      *> GR7 and §2023:14.9.30.4 GR24b overwrite the file position indicator
      *> once a START or READ has failed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OPN1385.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL FQ ASSIGN TO "l1opn13q.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-Q.
           SELECT OPTIONAL FR ASSIGN TO "l1opn13r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST-R.
           SELECT OPTIONAL FX ASSIGN TO "l1opn13x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-KEY
               FILE STATUS IS ST-X.
       DATA DIVISION.
       FILE SECTION.
       FD FQ.
       01 Q-REC PIC X(6).
       FD FR.
       01 R-REC PIC X(6).
       FD FX.
       01 X-REC.
          05 X-KEY PIC X(3).
          05 X-VAL PIC X(3).
       WORKING-STORAGE SECTION.
       01 RK   PIC 9(4).
       01 ST-Q PIC XX.
       01 ST-R PIC XX.
       01 ST-X PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> ---- sequential ------------------------------------------
           OPEN INPUT FQ
           DISPLAY "Q-OPEN=" ST-Q
           READ FQ AT END CONTINUE END-READ
           DISPLAY "Q-READ=" ST-Q
           CLOSE FQ
           DISPLAY "Q-CLOSE=" ST-Q
           OPEN INPUT FQ
           DISPLAY "Q-AGAIN=" ST-Q
           CLOSE FQ
      *> ---- relative --------------------------------------------
           OPEN INPUT FR
           DISPLAY "R-OPEN=" ST-R
           MOVE 1 TO RK
           START FR KEY IS >= RK
               INVALID KEY DISPLAY "R-INV=YES"
               NOT INVALID KEY DISPLAY "R-INV=NO"
           END-START
           DISPLAY "R-START=" ST-R
           CLOSE FR
           OPEN INPUT FR
           DISPLAY "R-AGAIN=" ST-R
           READ FR NEXT AT END CONTINUE END-READ
           DISPLAY "R-READ=" ST-R
           CLOSE FR
      *> ---- indexed ---------------------------------------------
           OPEN INPUT FX
           DISPLAY "X-OPEN=" ST-X
           MOVE "K01" TO X-KEY
           START FX KEY IS >= X-KEY
               INVALID KEY DISPLAY "X-INV=YES"
               NOT INVALID KEY DISPLAY "X-INV=NO"
           END-START
           DISPLAY "X-START=" ST-X
           CLOSE FX
           OPEN INPUT FX
           DISPLAY "X-AGAIN=" ST-X
           READ FX NEXT AT END CONTINUE END-READ
           DISPLAY "X-READ=" ST-X
           CLOSE FX
           EXIT PROGRAM.
       END PROGRAM L1OPN1385.
      *>--- test
      *> id: g85_bf24_10
      *> rules: [1985-GR-VII.4.3.4-14]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.4 GR14 - "When files are opened with the INPUT
      *> or I-O phrase, the file position indicator is set to 1." The
      *> next sequential READ then makes record 1 available
      *> (§1985:VII.4.4.4 GR4). The file holds SEQ001 SEQ002 SEQ003.
      *>   OPEN INPUT, two READs: Q1=SEQ001, Q2=SEQ002.
      *>   CLOSE, OPEN INPUT again: Q3=SEQ001 - the OPEN reset the
      *>   indicator, it did not resume at record 3.
      *>   CLOSE, OPEN I-O: Q4=SEQ001 - the I-O phrase also sets 1.
      *>   Two READs, CLOSE, OPEN I-O again: Q5=SEQ001.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2410.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FQ ASSIGN TO "g85bf2410.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FQ.
       01  Q-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FQ.
           MOVE "SEQ001" TO Q-REC.
           WRITE Q-REC.
           MOVE "SEQ002" TO Q-REC.
           WRITE Q-REC.
           MOVE "SEQ003" TO Q-REC.
           WRITE Q-REC.
           CLOSE FQ.
           OPEN INPUT FQ.
           READ FQ AT END DISPLAY "EOF-EARLY".
           DISPLAY "Q1=" Q-REC.
           READ FQ AT END DISPLAY "EOF-EARLY".
           DISPLAY "Q2=" Q-REC.
           CLOSE FQ.
           OPEN INPUT FQ.
           READ FQ AT END DISPLAY "EOF-EARLY".
           DISPLAY "Q3=" Q-REC.
           CLOSE FQ.
           OPEN I-O FQ.
           READ FQ AT END DISPLAY "EOF-EARLY".
           DISPLAY "Q4=" Q-REC.
           READ FQ AT END DISPLAY "EOF-EARLY".
           READ FQ AT END DISPLAY "EOF-EARLY".
           CLOSE FQ.
           OPEN I-O FQ.
           READ FQ AT END DISPLAY "EOF-EARLY".
           DISPLAY "Q5=" Q-REC.
           CLOSE FQ.
           EXIT PROGRAM.
       END PROGRAM G85BF2410.
      *>--- test
      *> id: g85_bf21_03
      *> rules: [1985-GR-VII.4.3.4-15]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.4 GR15 - OPEN EXTEND positions a sequential file
      *> immediately after its last logical record, the last record
      *> written in the file. ALPHA and BRAVO are written in output
      *> mode; the first OPEN EXTEND must place CHARLIE after BRAVO, and
      *> the second must place DELTA after CHARLIE, the record the
      *> previous extend wrote (not after BRAVO, the last record of the
      *> output run). An OPEN that positions at the beginning overwrites
      *> ALPHA; one that remembers the creating run loses CHARLIE.
      *> §1985:VII.1.3.5 - each successful OPEN EXTEND sets status 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2103.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-F ASSIGN TO "BF2103.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-F.
       01  F-REC                PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-FS                PIC XX.
       01  WS-CNT               PIC 9 VALUE 0.
       01  WS-EOF               PIC X VALUE "N".
       01  WS-CNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-F.
           MOVE "ALPHA" TO F-REC.
           WRITE F-REC.
           MOVE "BRAVO" TO F-REC.
           WRITE F-REC.
           CLOSE SEQ-F.
           OPEN EXTEND SEQ-F.
           DISPLAY "EXTEND 1 STATUS " WS-FS.
           MOVE "CHARLIE" TO F-REC.
           WRITE F-REC.
           CLOSE SEQ-F.
           OPEN EXTEND SEQ-F.
           DISPLAY "EXTEND 2 STATUS " WS-FS.
           MOVE "DELTA" TO F-REC.
           WRITE F-REC.
           CLOSE SEQ-F.
           OPEN INPUT SEQ-F.
           PERFORM READ-F UNTIL WS-EOF = "Y".
           CLOSE SEQ-F.
           EXIT PROGRAM.
       READ-F.
           READ SEQ-F
               AT END
                   MOVE "Y" TO WS-EOF
                   MOVE WS-CNT TO WS-CNT-E
                   DISPLAY "END AFTER " WS-CNT-E
               NOT AT END
                   ADD 1 TO WS-CNT
                   MOVE WS-CNT TO WS-CNT-E
                   DISPLAY "REC " WS-CNT-E " [" F-REC "]"
           END-READ.
       END PROGRAM G85BF2103.
      *>--- test
      *> id: 1985-GR-VII_4_3_4-16
      *> rules: [1985-GR-VII.4.3.4-16]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.4 GR16 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTLBL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO SEQDISK
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE
           LABEL RECORDS ARE STANDARD.
       01  SEQ-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE.
           MOVE "AAAAAA" TO SEQ-REC.
           WRITE SEQ-REC.
           CLOSE SEQ-FILE.
           OPEN EXTEND SEQ-FILE.
           MOVE "BBBBBB" TO SEQ-REC.
           WRITE SEQ-REC.
           CLOSE SEQ-FILE.
           OPEN INPUT SEQ-FILE.
           PERFORM READ-PARA UNTIL EOF-FLAG = "Y".
           CLOSE SEQ-FILE.
           EXIT PROGRAM.
       READ-PARA.
           READ SEQ-FILE AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N" DISPLAY SEQ-REC.
       END PROGRAM EXTLBL.
