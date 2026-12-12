*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3338_apply_commit_rollback
*> rules: [GR-12.4.6.3.4-1, GR-14.9.7.4-3, GR-14.9.7.4-5, GR-14.9.36.4-3, DOC-A.1-28, FMT-12.4.6.3.2, GR-12.4.6.3.4-5, GR-14.9.36.4-7, GR-9.1.18.1-p1, GR-9.1.18.2-p1, GR-9.1.18.3-p1, GR-9.1.18.4-p1, SR-12.4.6.3.3-9]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB3338 - the APPLY COMMIT clause over a RELATIVE file and a data item. ISO 14.9.7.4 GR3: "The execution
*> of the COMMIT statement permanently applies any changes made to the files specified in all the active APPLY
*> COMMIT clauses"; GR5: "The contents of all data-items referenced in the remaining active APPLY COMMIT clauses
*> are saved". ISO 14.9.36.4 GR3: "All files and data-items referenced in active APPLY COMMIT clauses are restored
*> to the state they were in at the execution of the last COMMIT statement ... It also includes the file status
*> data items". Expected, from those rules: record 1 written before the COMMIT survives; record 2 written after it
*> is gone after the ROLLBACK; WS-COUNT is back to the 1 the COMMIT saved; the FILE STATUS item holds the '00' it
*> held at the COMMIT; and a ROLLBACK with no change since the COMMIT restores the same state again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338AR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338ar.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-COUNT.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 FS PIC XX.
       01 WS-COUNT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE "AAAA" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           COMMIT
           MOVE 2 TO RK
           MOVE "BBBB" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           MOVE "99" TO FS
           DISPLAY "BEFORE ROLLBACK COUNT=" WS-COUNT " FS=" FS
           ROLLBACK
           DISPLAY "AFTER ROLLBACK COUNT=" WS-COUNT " FS=" FS
           ROLLBACK
           DISPLAY "AGAIN COUNT=" WS-COUNT " FS=" FS
           CLOSE RELF
           OPEN INPUT RELF
           MOVE 2 TO RK
           READ RELF
               INVALID KEY DISPLAY "RECORD 2 ABSENT FS=" FS
           END-READ
           MOVE 1 TO RK
           READ RELF
               INVALID KEY DISPLAY "RECORD 1 ABSENT"
               NOT INVALID KEY DISPLAY "RECORD 1=" RREC
           END-READ
           CLOSE RELF
           GOBACK.
END PROGRAM PB3338AR.
*>--- test
*> id: pb3544_item8_rollback_in_merge_output_procedure_ec_flow
*> rules: [GR-14.9.36.4-2, GR-14.6.13.1.3-5, GR-14.6.13.1.3-8]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3544 - the MERGE arm of item 8's ROLLBACK (wave 1156 A, review lead R1-2); the
      *> SORT input-procedure arm is pb3544_item8_rollback_in_sort_procedure_ec_flow:
      *>   cite.py: OK 14.6.13.1.3 8) "However, if there is a fatal exception condition for a file
      *>   subject to an active APPLY COMMIT clause, then a ROLLBACK statement is executed
      *>   unconditionally."
      *>   cite.py: OK 14.9.36.4 2) "If this statement is attempted to be executed under the control
      *>   of a recursive runtime element or a file SORT or MERGE statement, then the exception
      *>   condition EC-FLOW-ROLLBACK is set to exist."
      *>   cite.py: OK 14.6.13.1.3 5) "If checking for the exception condition is enabled and there
      *>   is an applicable USE statement ... the associated declarative is executed. If execution
      *>   of the declarative completes normally the execution of the run unit is terminated
      *>   abnormally as specified in 14.6.12".
      *> EC-I-O checking is off and EC-FLOW-ROLLBACK checking is on. The READ of RELF in the MERGE's
      *> output procedure, RELF open OUTPUT, answers '47' (fatal) into FS; item 8's ROLLBACK is
      *> attempted under the MERGE, so EC-FLOW-ROLLBACK exists instead and nothing is rolled back:
      *> the declarative sees WS-COUNT at 0002 and FS at '47', not the 0001 and '00' the COMMIT saved.
      *> It completes normally, and the run unit ends abnormally. Expected: the declarative's one
      *> line and nothing after it. Before PB3544 item 8 rolled RELF and WS-COUNT back under the
      *> MERGE and raised nothing (OUT-P COUNT=0001 FS=00, AFTER MERGE ...).
       >>TURN EC-FLOW-ROLLBACK CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3544MR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "p3544mr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
           SELECT IN1 ASSIGN TO "p3544mr-1.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT IN2 ASSIGN TO "p3544mr-2.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT MWK ASSIGN TO "p3544mr.tmp".
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-COUNT.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       FD IN1.
       01 I1REC PIC X(10).
       FD IN2.
       01 I2REC PIC X(10).
       SD MWK.
       01 MREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 FS PIC XX.
       01 WS-COUNT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-ROLLBACK.
       H-P.
           DISPLAY "COUNT=" WS-COUNT " FS=" FS " HANDLED=" FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT IN1
           MOVE "A1" TO I1REC
           WRITE I1REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "B1" TO I2REC
           WRITE I2REC
           CLOSE IN2
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE "AAAA" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           COMMIT
           MOVE 2 TO RK
           MOVE "BBBB" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           MERGE MWK ON ASCENDING KEY MREC
               USING IN1 IN2
               OUTPUT PROCEDURE IS OUT-P
           DISPLAY "AFTER MERGE COUNT=" WS-COUNT " FS=" FS
           GOBACK.
       OUT-P.
           READ RELF
           DISPLAY "OUT-P COUNT=" WS-COUNT " FS=" FS.
END PROGRAM P3544MR.
*>--- test
*> id: pb3544_item8_rollback_in_sort_procedure_ec_flow
*> rules: [GR-14.9.36.4-2, GR-14.6.13.1.3-5, GR-14.6.13.1.3-8]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3544 - item 8's ROLLBACK is a ROLLBACK STATEMENT, so the ROLLBACK statement's
      *> GR2 holds for it:
      *>   cite.py: OK 14.6.13.1.3 8) "However, if there is a fatal exception condition for a file
      *>   subject to an active APPLY COMMIT clause, then a ROLLBACK statement is executed
      *>   unconditionally."
      *>   cite.py: OK 14.9.36.4 2) "If this statement is attempted to be executed under the control
      *>   of a recursive runtime element or a file SORT or MERGE statement, then the exception
      *>   condition EC-FLOW-ROLLBACK is set to exist."
      *>   cite.py: OK 14.6.13.1.3 5) "If checking for the exception condition is enabled and there
      *>   is an applicable USE statement ... the associated declarative is executed. If execution
      *>   of the declarative completes normally the execution of the run unit is terminated
      *>   abnormally as specified in 14.6.12".
      *> EC-I-O checking is off and EC-FLOW-ROLLBACK checking is on. The READ of RELF in the SORT's
      *> input procedure, RELF open OUTPUT, answers '47' (fatal); item 8's ROLLBACK is attempted
      *> under the SORT, so EC-FLOW-ROLLBACK exists instead and nothing is rolled back; its
      *> declarative runs and completes normally, and the run unit ends abnormally. Expected: the
      *> declarative's one line and nothing after it. The defect rolled RELF and WS-COUNT back under
      *> the SORT and raised nothing (IN-P COUNT=0001 FS=00, AFTER SORT ...).
       >>TURN EC-FLOW-ROLLBACK CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3544FR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "p3544fr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
           SELECT SWK ASSIGN TO "p3544fr.tmp".
           SELECT OUTF ASSIGN TO "p3544fr-out.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-COUNT.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       SD SWK.
       01 SREC PIC X(10).
       FD OUTF.
       01 OREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 FS PIC XX.
       01 WS-COUNT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-ROLLBACK.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE "AAAA" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           COMMIT
           MOVE 2 TO RK
           MOVE "BBBB" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           SORT SWK ON ASCENDING KEY SREC
               INPUT PROCEDURE IS IN-P
               GIVING OUTF
           DISPLAY "AFTER SORT COUNT=" WS-COUNT " FS=" FS
           GOBACK.
       IN-P.
           READ RELF
           DISPLAY "IN-P COUNT=" WS-COUNT " FS=" FS.
END PROGRAM P3544FR.
*>--- test
*> id: pb3544_item8_rollback_in_sort_procedure_unchecked
*> rules: [GR-14.9.36.4-2, GR-14.6.13.1.3-8]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3544 - the checking-off half of pb3544_item8_rollback_in_sort_procedure_ec_flow:
      *>   cite.py: OK 14.6.13.1.3 8) "However, if there is a fatal exception condition for a file
      *>   subject to an active APPLY COMMIT clause, then a ROLLBACK statement is executed
      *>   unconditionally."
      *>   cite.py: OK 14.9.36.4 2) "If this statement is attempted to be executed under the control
      *>   of a recursive runtime element or a file SORT or MERGE statement, then the exception
      *>   condition EC-FLOW-ROLLBACK is set to exist."
      *> No checking is enabled. The READ of RELF in the SORT's input procedure, RELF open OUTPUT,
      *> answers '47' (fatal) into FS, which covers it, so the run unit continues; item 8's ROLLBACK
      *> is attempted under the SORT, EC-FLOW-ROLLBACK exists with checking off, and nothing is
      *> rolled back (docs/CONFORMANCE.md A.4.3: a forbidden statement with checking off is not
      *> executed). Expected: WS-COUNT keeps 0002 and FS '47' in the procedure and after the SORT;
      *> the program's own ROLLBACK after the SORT then finds the transaction and restores 0001,
      *> '00' and the file without record 2. The defect rolled back inside the SORT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3544FO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "p3544fo.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
           SELECT SWK ASSIGN TO "p3544fo.tmp".
           SELECT OUTF ASSIGN TO "p3544fo-out.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-COUNT.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       SD SWK.
       01 SREC PIC X(10).
       FD OUTF.
       01 OREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 FS PIC XX.
       01 WS-COUNT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE "AAAA" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           COMMIT
           MOVE 2 TO RK
           MOVE "BBBB" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           SORT SWK ON ASCENDING KEY SREC
               INPUT PROCEDURE IS IN-P
               GIVING OUTF
           DISPLAY "AFTER SORT COUNT=" WS-COUNT " FS=" FS
           ROLLBACK
           DISPLAY "AFTER ROLLBACK COUNT=" WS-COUNT " FS=" FS
           CLOSE RELF
           OPEN INPUT RELF
           MOVE 2 TO RK
           READ RELF
               INVALID KEY DISPLAY "RECORD 2 ABSENT"
               NOT INVALID KEY DISPLAY "RECORD 2=" RREC
           END-READ
           CLOSE RELF
           GOBACK.
       IN-P.
           READ RELF
           DISPLAY "IN-P COUNT=" WS-COUNT " FS=" FS.
END PROGRAM P3544FO.
*>--- test
*> id: pb3544_item8_rollback_under_recursive_element_unchecked
*> rules: [GR-14.9.36.4-2, GR-14.6.13.1.3-8, GR-12.4.6.3.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3544 - the RECURSION arm of item 8's ROLLBACK (wave 1156 A, review lead R1-2):
      *>   cite.py: OK 14.6.13.1.3 8) "However, if there is a fatal exception condition for a file
      *>   subject to an active APPLY COMMIT clause, then a ROLLBACK statement is executed
      *>   unconditionally."
      *>   cite.py: OK 14.9.36.4 2) "If this statement is attempted to be executed under the control
      *>   of a recursive runtime element or a file SORT or MERGE statement, then the exception
      *>   condition EC-FLOW-ROLLBACK is set to exist."
      *>   cite.py: OK 12.4.6.3.4 3) "If a runtime element that contains an APPLY COMMIT clause is
      *>   attempted to be activated under the control of a recursive runtime element, then the
      *>   EC-FLOW-APPLY exception condition is set to exist."
      *> P3544RU names the EXTERNAL RELATIVE file RELF and WS-COUNT in its APPLY COMMIT clause
      *> (active from its activation, 12.4.6.3.4 GR5), writes record 1, COMMITs, writes record 2
      *> and calls the RECURSIVE P3544RR, which calls P3544RS. P3544RS describes RELF with its own
      *> clause (12.4.6.3.4 GR2, 14.8.4.2); activated under P3544RR it stays inactive (GR3, checking
      *> off), but RELF is still subject to P3544RU's active clause. No checking is enabled. P3544RS's
      *> READ of RELF, open OUTPUT, answers '47' (fatal) into FS, which covers it, so the run unit
      *> continues; item 8's ROLLBACK is attempted under the recursive P3544RR, EC-FLOW-ROLLBACK
      *> exists with checking off, and nothing is rolled back (docs/CONFORMANCE.md A.4.3: a
      *> forbidden statement with checking off is not executed). Expected: WS-COUNT keeps 0002 and FS
      *> '47' in P3544RS and after the CALL; P3544RU's own ROLLBACK, with no recursive element active,
      *> then restores 0001, '00' (14.9.36.4 GR3: "It also includes the file status data items") and
      *> the file without record 2. Before PB3544 item 8 rolled back under the recursive element
      *> (IN-S COUNT=0001 FS=00).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3544RU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "p3544ru.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-COUNT.
       DATA DIVISION.
       FILE SECTION.
       FD RELF IS EXTERNAL.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) EXTERNAL.
       01 FS PIC XX EXTERNAL.
       01 WS-COUNT PIC 9(4) EXTERNAL.
       PROCEDURE DIVISION.
           MOVE 0 TO WS-COUNT
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE "AAAA" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           COMMIT
           MOVE 2 TO RK
           MOVE "BBBB" TO RREC
           WRITE RREC
           ADD 1 TO WS-COUNT
           CALL "P3544RR"
           DISPLAY "AFTER CALL COUNT=" WS-COUNT " FS=" FS
           ROLLBACK
           DISPLAY "AFTER ROLLBACK COUNT=" WS-COUNT " FS=" FS
           CLOSE RELF
           OPEN INPUT RELF
           MOVE 2 TO RK
           READ RELF
               INVALID KEY DISPLAY "RECORD 2 ABSENT"
               NOT INVALID KEY DISPLAY "RECORD 2=" RREC
           END-READ
           CLOSE RELF
           GOBACK.
       END PROGRAM P3544RU.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3544RR RECURSIVE.
       PROCEDURE DIVISION.
           CALL "P3544RS"
           GOBACK.
       END PROGRAM P3544RR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3544RS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "p3544ru.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-COUNT.
       DATA DIVISION.
       FILE SECTION.
       FD RELF IS EXTERNAL.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) EXTERNAL.
       01 FS PIC XX EXTERNAL.
       01 WS-COUNT PIC 9(4) EXTERNAL.
       PROCEDURE DIVISION.
           READ RELF
           DISPLAY "IN-S COUNT=" WS-COUNT " FS=" FS
           GOBACK.
       END PROGRAM P3544RS.
*>--- test
*> id: pb2306_linage_page_rollback
*> rules: [GR-14.9.36.4-3, GR-9.1.18.2-p1, GR-13.18.34.4-4, GR-13.18.34.4-7, GR-14.9.51.4-26]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB2306 - a LINAGE file under an APPLY COMMIT clause: a ROLLBACK restores its logical page with its records.
*> ISO 9.1.18.2: "Apart from sort-merge files and report writer files, any type of file on a mass storage device may be
*> specified" (cite.py: OK §2023:9.1.18.2). ISO 14.9.36.4 GR3: files referenced in active APPLY COMMIT clauses "are
*> restored to the state they were in at the execution of the last COMMIT statement" (OK §2023:14.9.36.4 GR3). The
*> file's state includes where its device stands on the logical page, which LINAGE-COUNTER reports (13.18.34.4 GR7, OK
*> §2023:13.18.34.4 GR7): docs/rearchitecture/DESIGN-runtime-library.md 2.2.2.7 restores the page from the snapshot the
*> last COMMIT took, since the bytes it describes are the ones the truncation kept.
*> THE PAGE: LINAGE 3 LINES AT TOP 1, so a logical page is 4 lines (GR1): line 1 the top margin (GR4, OK
*> §2023:13.18.34.4 GR4), lines 2-4 the body. OPEN OUTPUT puts the counter at 1 (GR7 d).
*>   W1 AFTER 1: the margin reaches the medium (physical line 1), the counter goes 1 -> 2 and AAAA is on body line 2 =
*>       physical line 3. COMMIT.
*>   W2 AFTER 1: counter 3, BBBB on physical line 4.
*>   W3 AFTER 1: counter 4 is past the page body: 14.9.51.4 GR26 a), "the device is repositioned to the first line that
*>       may be written on the next logical page" (OK §2023:14.9.51.4 GR26), counter 1, CCCC on page 2.
*>   ROLLBACK: the file holds what the COMMIT kept (two margin-and-body line ends and AAAA) and the counter is the 2 the
*>       COMMIT saw - not W3's 1, nor a fresh page's.
*>   W4 AFTER 1: from that page state, counter 3 and DDDD on physical line 4, where BBBB was.
*> Read back as LINE SEQUENTIAL (after a COMMIT ends the transaction's hold): blank, blank, AAAA, DDDD. A ROLLBACK that
*> restored the bytes but not the page would put DDDD on page 2 (counter 2 from W3's 1) or overprint; one that restored
*> neither would keep BBBB and CCCC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2306LR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "pb2306lr.txt"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT R ASSIGN TO "pb2306lr.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS RS.
       I-O-CONTROL.
           APPLY COMMIT ON P.
       DATA DIVISION.
       FILE SECTION.
       FD P LINAGE IS 3 LINES LINES AT TOP 1.
       01 PREC PIC X(4).
       FD R.
       01 RREC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RS PIC XX.
       01 LC PIC 99.
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           OPEN OUTPUT P
           MOVE "AAAA" TO PREC
           WRITE PREC AFTER ADVANCING 1 LINE
           MOVE LINAGE-COUNTER TO LC
           DISPLAY "W1 FS=" FS " LC=" LC
           COMMIT
           MOVE "BBBB" TO PREC
           WRITE PREC AFTER ADVANCING 1 LINE
           MOVE LINAGE-COUNTER TO LC
           DISPLAY "W2 FS=" FS " LC=" LC
           MOVE "CCCC" TO PREC
           WRITE PREC AFTER ADVANCING 1 LINE
           MOVE LINAGE-COUNTER TO LC
           DISPLAY "W3 FS=" FS " LC=" LC
           ROLLBACK
           MOVE LINAGE-COUNTER TO LC
           DISPLAY "ROLLBACK LC=" LC
           MOVE "DDDD" TO PREC
           WRITE PREC AFTER ADVANCING 1 LINE
           MOVE LINAGE-COUNTER TO LC
           DISPLAY "W4 FS=" FS " LC=" LC
           CLOSE P
           COMMIT
           OPEN INPUT R
           DISPLAY "OPEN R=" RS
           PERFORM UNTIL RS NOT = "00"
               READ R
                   AT END CONTINUE
                   NOT AT END
                       ADD 1 TO N
                       DISPLAY "R" N "=[" RREC "]"
               END-READ
           END-PERFORM
           CLOSE R
           GOBACK.
END PROGRAM PB2306LR.
*>--- test
*> id: pb3340_sequential_file_under_apply_commit
*> rules: [GR-9.1.18.2-p1, GR-9.1.18.3-p1, GR-9.1.18.4-p1, GR-14.9.7.4-3, GR-14.9.36.4-3, GR-12.4.6.3.4-1, GR-14.6.11-1, GR-14.9.7.4-4, GR-9.1.16-p7, GR-9.1.16-p8, GR-9.1.17-p1, GR-9.1.18.1-p1, GR-9.1.18.5-p1]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB3340 - a SEQUENTIAL file (record sequential, and line sequential) under an APPLY COMMIT clause.
*> ISO 9.1.18.2: "Apart from sort-merge files and report writer files, any type of file on a mass storage device may be
*> specified." ISO 14.9.7.4 GR3: "The execution of the COMMIT statement permanently applies any changes made to the files
*> specified in all the active APPLY COMMIT clauses". ISO 14.9.36.4 GR3: "All files and data-items referenced in active
*> APPLY COMMIT clauses are restored to the state they were in at the execution of the last COMMIT statement or the start
*> of the run unit if no COMMIT statements had previously been executed." "It also includes the file status data items".
*> ISO 14.9.10.4, the NOTE under GR15: "Such files can still be deleted, however if they are, then in the event of a
*> rollback they will be restored". ISO 14.9.27.4 GR18: "the successful execution of the OPEN statement creates the file",
*> so a file created since the last COMMIT is absent again after a ROLLBACK (the state then was "no file"); G is OPTIONAL,
*> so its OPEN INPUT then answers '05' (ISO 9.1.13.2 item 4 a)), a successful OPEN - a '35' would be a fatal condition on a
*> file subject to the clause, whose item 8 ROLLBACK (ISO 14.6.13.1.3) would restore the FILE STATUS item it was told in.
*> Each leg can fail on its own: an append a ROLLBACK keeps (C1 C2 X1), a rewritten record it keeps (Y1 C2), an OPEN
*> OUTPUT it keeps (Z1 alone), a DELETE FILE it keeps (status 35 at the reopen), a created file it keeps (status 00 for G
*> instead of 05), a line sequential append it keeps (3 lines), and a COMMIT that did not keep its change (no X2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3340SQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb3340f.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT OPTIONAL G ASSIGN TO "pb3340g.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS GS.
           SELECT L ASSIGN TO "pb3340l.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS LS.
       I-O-CONTROL.
           APPLY COMMIT ON F G L.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FREC PIC X(2).
       FD G.
       01 GREC PIC X(2).
       FD L.
       01 LREC PIC X(2).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 GS PIC XX.
       01 LS PIC XX.
       01 N PIC 9.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           WRITE FREC FROM "C1"
           WRITE FREC FROM "C2"
           CLOSE F
           OPEN OUTPUT L
           WRITE LREC FROM "L1"
           WRITE LREC FROM "L2"
           CLOSE L
           COMMIT
           PERFORM SHOW-F
      *> An append undone: the file is truncated to its length at the COMMIT.
           OPEN EXTEND F
           WRITE FREC FROM "X1"
           CLOSE F
           ROLLBACK
           PERFORM SHOW-F
      *> A record rewritten in place, undone.
           OPEN I-O F
           READ F
           MOVE "Y1" TO FREC
           REWRITE FREC
           CLOSE F
           ROLLBACK
           PERFORM SHOW-F
      *> An append committed.
           OPEN EXTEND F
           WRITE FREC FROM "X2"
           CLOSE F
           COMMIT
           PERFORM SHOW-F
      *> An OPEN OUTPUT of the existing file, undone: the file as it was.
           OPEN OUTPUT F
           WRITE FREC FROM "Z1"
           CLOSE F
           ROLLBACK
           PERFORM SHOW-F
      *> A DELETE FILE after a CLOSE, undone (the NOTE under 14.9.10.4 GR15).
           OPEN INPUT F
           CLOSE F
           DELETE FILE F
           DISPLAY "DELETE FILE F " FS
           ROLLBACK
           PERFORM SHOW-F
      *> A creation undone: the file is absent again.
           OPEN OUTPUT G
           WRITE GREC FROM "G1"
           CLOSE G
           ROLLBACK
           OPEN INPUT G
           DISPLAY "OPEN INPUT G AFTER ROLLBACK " GS
      *> A line sequential append undone.
           OPEN EXTEND L
           WRITE LREC FROM "L3"
           CLOSE L
           ROLLBACK
           MOVE 0 TO N
           OPEN INPUT L
           PERFORM UNTIL LS NOT = "00"
               READ L
                   AT END CONTINUE
                   NOT AT END ADD 1 TO N
               END-READ
           END-PERFORM
           CLOSE L
           DISPLAY "L RECORDS " N
           GOBACK.
       SHOW-F.
           OPEN INPUT F
           IF FS NOT = "00"
               DISPLAY "OPEN INPUT F " FS
           ELSE
               DISPLAY "F:" WITH NO ADVANCING
               PERFORM UNTIL FS NOT = "00"
                   READ F
                       AT END DISPLAY " END"
                       NOT AT END DISPLAY " " FREC WITH NO ADVANCING
                   END-READ
               END-PERFORM
               CLOSE F
           END-IF.
END PROGRAM PB3340SQ.
*>--- test
*> id: pb3492_keyed_file_replaced_or_removed
*> rules: [GR-9.1.18.4-p1, GR-9.1.18.5-p1, GR-14.9.36.4-3, GR-14.9.7.4-3, GR-14.9.27.4-18, GR-14.9.10.4-15]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB3492 - a RELATIVE and an INDEXED file under an APPLY COMMIT clause, each replaced by an OPEN OUTPUT, removed
*> by a DELETE FILE and created, since the last COMMIT. ISO 14.9.36.4 GR3: "All files and data-items referenced in active
*> APPLY COMMIT clauses are restored to the state they were in at the execution of the last COMMIT statement or the start
*> of the run unit if no COMMIT statements had previously been executed." ISO 14.9.27.4 GR18: "After the creation of the
*> file, the file contains no records" - the keyed store cannot undo that from inside the file it replaces, so the file
*> is captured into the run unit's transaction journal first (DESIGN-runtime-library.md 2.2.2.14). ISO 14.9.10.4, the NOTE
*> under GR15: "Such files can still be deleted, however if they are, then in the event of a rollback they will be
*> restored to the state they were in at the last commit" - and GR15's conflict is a file "locked by another file
*> connector", which the connector's own kept handle is not, so the DELETE FILE after a CLOSE answers 00, not 62.
*> ISO 14.9.7.4 GR3: "The execution of the COMMIT statement permanently applies any changes made to the files".
*> Both files are OPTIONAL, so an OPEN INPUT of an absent one answers 05 (ISO 9.1.13.2 item 4 a)) and no fatal 35 brings
*> item 8's ROLLBACK (ISO 14.6.13.1.3) in. Each leg fails on its own: a replacement a ROLLBACK keeps (record 1 absent,
*> record 2 present), an uncommitted change made before the capture that the ROLLBACK keeps (record 3 / K3 present), a
*> DELETE FILE refused 62 or kept (05 at the reopen after the ROLLBACK), a COMMIT that does not keep the replacement and
*> the removal, and a creation that the ROLLBACK keeps (00 instead of 05), whether its connector was CLOSEd at the
*> ROLLBACK or is still OPEN on the file (GR3 leaves the open mode: the connector stays open on no file, and its next
*> WRITE creates the file again).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3492KY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL R ASSIGN TO "pb3492r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
           SELECT OPTIONAL X ASSIGN TO "pb3492x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XK
               FILE STATUS IS XS.
       I-O-CONTROL.
           APPLY COMMIT ON R X.
       DATA DIVISION.
       FILE SECTION.
       FD R.
       01 RREC PIC X(4).
       FD X.
       01 XREC.
          05 XK PIC X(2).
          05 XD PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 FS PIC XX.
       01 XS PIC XX.
       01 N PIC 9.
       01 LINE-OUT PIC X(60).
       01 P PIC 99.
       PROCEDURE DIVISION.
       MAIN-LINE.
      *> The committed state: R holds record 1, X holds K1.
           OPEN OUTPUT R
           MOVE 1 TO RK
           MOVE "AAAA" TO RREC
           WRITE RREC
           CLOSE R
           OPEN OUTPUT X
           MOVE "K1" TO XK
           MOVE "AAAA" TO XD
           WRITE XREC
           CLOSE X
           COMMIT
           PERFORM SHOW-FILES
      *> Leg 1: an uncommitted change, then an OPEN OUTPUT that replaces each file; ROLLBACK restores both.
           OPEN I-O R
           MOVE 3 TO RK
           MOVE "CCCC" TO RREC
           WRITE RREC
           CLOSE R
           OPEN OUTPUT R
           DISPLAY "OPEN OUTPUT R " FS
           MOVE 2 TO RK
           MOVE "BBBB" TO RREC
           WRITE RREC
           CLOSE R
           OPEN I-O X
           MOVE "K3" TO XK
           MOVE "CCCC" TO XD
           WRITE XREC
           CLOSE X
           OPEN OUTPUT X
           DISPLAY "OPEN OUTPUT X " XS
           MOVE "K2" TO XK
           MOVE "BBBB" TO XD
           WRITE XREC
           CLOSE X
           ROLLBACK
           PERFORM SHOW-FILES
      *> Leg 2: an uncommitted change, then a DELETE FILE after the CLOSE; ROLLBACK restores both.
           OPEN I-O R
           MOVE 4 TO RK
           MOVE "DDDD" TO RREC
           WRITE RREC
           CLOSE R
           DELETE FILE R
           DISPLAY "DELETE FILE R " FS
           OPEN I-O X
           MOVE "K4" TO XK
           MOVE "DDDD" TO XD
           WRITE XREC
           CLOSE X
           DELETE FILE X
           DISPLAY "DELETE FILE X " XS
           OPEN INPUT R
           DISPLAY "OPEN INPUT R AFTER DELETE " FS
           CLOSE R
           ROLLBACK
           PERFORM SHOW-FILES
      *> Leg 3: a COMMIT keeps a replacement and a removal.
           OPEN OUTPUT R
           MOVE 2 TO RK
           MOVE "BBBB" TO RREC
           WRITE RREC
           CLOSE R
           DELETE FILE X
           DISPLAY "DELETE FILE X " XS
           COMMIT
           PERFORM SHOW-FILES
      *> Leg 4: a file created since the last COMMIT is absent again after a ROLLBACK.
           OPEN OUTPUT X
           DISPLAY "OPEN OUTPUT X CREATES " XS
           MOVE "K5" TO XK
           MOVE "EEEE" TO XD
           WRITE XREC
           CLOSE X
           ROLLBACK
           PERFORM SHOW-FILES
      *> Leg 5: a creation rolled back while its connector is still OPEN: the file is gone and the connector
      *> stays open on no file - a READ finds no record (23) and its next WRITE creates the file again, which
      *> the COMMIT keeps.
           OPEN I-O X
           DISPLAY "OPEN I-O X CREATES " XS
           MOVE "K6" TO XK
           MOVE "FFFF" TO XD
           WRITE XREC
           ROLLBACK
           MOVE "K6" TO XK
           READ X
               INVALID KEY DISPLAY "READ X AFTER ROLLBACK " XS
           END-READ
           MOVE "K3" TO XK
           MOVE "GGGG" TO XD
           WRITE XREC
           DISPLAY "WRITE X AFTER ROLLBACK " XS
           COMMIT
           CLOSE X
           PERFORM SHOW-FILES
      *> Leg 6: the same creation rolled back while OPEN with nothing written after it: no file, never the
      *> empty file the rolled-back OPEN made (05 at the reopen).
           DELETE FILE X
           DISPLAY "DELETE FILE X " XS
           COMMIT
           OPEN OUTPUT X
           DISPLAY "OPEN OUTPUT X CREATES " XS
           MOVE "K4" TO XK
           MOVE "HHHH" TO XD
           WRITE XREC
           ROLLBACK
           CLOSE X
           DISPLAY "CLOSE X AFTER ROLLBACK " XS
           PERFORM SHOW-FILES
           GOBACK.
       SHOW-FILES.
           MOVE SPACES TO LINE-OUT
           MOVE 1 TO P
           OPEN INPUT R
           STRING "R " FS ":" DELIMITED BY SIZE INTO LINE-OUT WITH POINTER P
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 4
               MOVE N TO RK
               READ R
                   INVALID KEY CONTINUE
                   NOT INVALID KEY
                       STRING " " N "=" RREC DELIMITED BY SIZE INTO LINE-OUT WITH POINTER P
               END-READ
           END-PERFORM
           CLOSE R
           DISPLAY LINE-OUT
           MOVE SPACES TO LINE-OUT
           MOVE 1 TO P
           OPEN INPUT X
           STRING "X " XS ":" DELIMITED BY SIZE INTO LINE-OUT WITH POINTER P
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 5
               MOVE "K" TO XK(1:1)
               MOVE N TO XK(2:1)
               READ X
                   INVALID KEY CONTINUE
                   NOT INVALID KEY
                       STRING " " XK "=" XD DELIMITED BY SIZE INTO LINE-OUT WITH POINTER P
               END-READ
           END-PERFORM
           CLOSE X
           DISPLAY LINE-OUT.
END PROGRAM PB3492KY.
*>--- test
*> id: pb812-rollback-in-inverted-sort-procedure
*> rules: [SR-14.9.36.3-2, GR-14.9.36.4-2]
*> portable: unverified
*>---
      *> kb/Work PB812 - ROLLBACK written in an INVERTED sort input procedure.
      *>   cite.py --check 14.9.36.3 "This statement shall not be specified in the input or
      *>     output procedure of a MERGE or SORT statement." -> OK §2023:14.9.36.3 SR2
      *> INPUT PROCEDURE IS IN-B THRU IN-A names an inverted range: IN-A stands before IN-B,
      *> which §2023:14.9.28.4 GR6 permits. The ROLLBACK in IN-A is written in the input
      *> procedure, so SR2 refuses it, AT the ROLLBACK statement (the diagnostic used to carry
      *> no source position). A numeric Start..End interval over this pair is empty, which
      *> is how the statement once escaped the ban; PcRange.Spans is the lexical test.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB812RB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SWK ASSIGN TO "PB812RB.tmp".
           SELECT F3 ASSIGN TO "PB812RB3.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SWK.
       01 SW-REC.
          05 SW-KEY PIC 9(4).
       FD F3.
       01 R3 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SWK ON ASCENDING KEY SW-KEY
               INPUT PROCEDURE IS IN-B THRU IN-A
               GIVING F3
           STOP RUN.
       IN-A.
           ROLLBACK.
       IN-B.
           MOVE 1 TO SW-KEY
           RELEASE SW-REC.
*>--- test
*> id: pb3540_rollback_in_factory_method
*> rules: [SR-9.1.18.6-p1, SR-14.9.36.3-1]
*> portable: unverified
*>---
*> kb/Work PB3540 - the static reach of ISO 9.1.18.6 for a FACTORY method and ROLLBACK: "APPLY COMMIT clauses, and the
*> COMMIT and ROLLBACK statements are not permitted in factory and object classes, nor in any of their methods nor in
*> any runtime elements that they invoke." A ROLLBACK written in a method of a factory definition is refused at
*> translation: 14.9.36.3 SR1 reads "This statement shall not be specified in a recursive source element." (8.6.6:
*> "Functions and methods are always recursive."), COBOL1690. Its object-method twin for COMMIT is
*> pb3540_commit_in_object_method.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3540H.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB3540J.
       PROCEDURE DIVISION.
           INVOKE PB3540J "DOWORK"
           STOP RUN.
       END PROGRAM PB3540H.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB3540J INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. DOWORK.
       PROCEDURE DIVISION.
       MMAIN.
           ROLLBACK.
       END METHOD DOWORK.
       END FACTORY.
       END CLASS PB3540J.
