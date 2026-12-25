*>--- conformance-case
*> id: pb7903_rollback_open_state_indexed
*> rules: [GR-14.9.36.4-3, GR-9.1.15-p8, GR-9.1.18.4-p1, GR-9.1.18.1-p1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-32, A.3-34, A.3-35, A.4.3, A.4.7, A.4.12]
*> source-format: free
*>---
*> kb/Work PB7903 - whether a indexed file under an APPLY COMMIT clause is open is part of what a ROLLBACK restores.
*> ISO 14.9.36.4 GR3: "All files and data-items referenced in active APPLY COMMIT clauses are restored to the state they
*> were in at the execution of the last COMMIT statement or the start of the run unit if no COMMIT statements had
*> previously been executed. This includes the setting of all file and record locks on those files."
*> ISO 9.1.15: "In the case of a file subject to commit and rollback, where a file was not open prior to the previous
*> commit or if none the start of the run unit and was subsequently opened, the file lock is released by the ROLLBACK
*> statement." (cite.py: OK 14.9.36.4 3); OK 9.1.15)
*> A is under commit control; B is a second connector for the same physical file, SHARING WITH NO OTHER, which no clause
*> names: its OPEN answers 61 (9.1.13.9) while A is open and is successful once A's file lock is released. Both are
*> OPTIONAL: an absent file's OPEN INPUT is 05. Checking is on, so a fatal status goes to the declarative and RESUME
*> continues with no ROLLBACK (14.6.13.1.3 item 8 needs checking off).
*> Leg 1: no COMMIT yet. A is opened and creates the file; ROLLBACK: A was not open and there was no file, so B's OPEN is
*>   05 and A's own is 00 (41 if A had stayed open).
*> Leg 2: A is open OUTPUT at the COMMIT, then WRITE and CLOSE; ROLLBACK: A is open OUTPUT again (B 61, WRITE 00), the
*>   committed records are kept and the next record follows them.
*> Leg 3: A is closed at the COMMIT, then OPEN EXTEND and WRITE; ROLLBACK: B's OPEN is 00, the record is gone.
*> Leg 4: A is open INPUT at the COMMIT with record K1 read, then READ and CLOSE; ROLLBACK: A is open INPUT again with the
*>   COMMIT's file position indicator (docs/conformance/5/A.4.3.md), so READ delivers K2.
*> Leg 5: from the same COMMIT, CLOSE, OPEN OUTPUT and WRITE; ROLLBACK: the file has its records again and A is open INPUT:
*>   READ delivers K2 and a REWRITE is 49.
*> Leg 6: A is open I-O at the COMMIT, then READ, REWRITE and CLOSE; ROLLBACK: READ delivers the committed K1 and a REWRITE
*>   is 00.
*> Leg 7: A is closed at the COMMIT, then OPEN and CLOSE; ROLLBACK leaves it closed: B's OPEN is 00.
*> Leg 8: A is open EXTEND at the COMMIT, then WRITE and CLOSE; ROLLBACK: a WRITE is 00 and follows the committed records.
*> Leg 9: A's last READ before the COMMIT was the at end condition, then CLOSE; ROLLBACK: A's next READ is 46 (9.1.13.7
*>   item 6), as it was at the COMMIT.
      >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7903I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL A ASSIGN TO "pb7903i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               SHARING WITH ALL OTHER
               RECORD KEY IS AK
               FILE STATUS IS SA.
           SELECT OPTIONAL B ASSIGN TO "pb7903i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               SHARING WITH NO OTHER
               RECORD KEY IS BK
               FILE STATUS IS SB.
       I-O-CONTROL.
           APPLY COMMIT ON A.
       DATA DIVISION.
       FILE SECTION.
       FD A.
       01 AREC.
          05 AK PIC X(2).
          05 AD PIC X(4).
       FD B.
       01 BREC.
          05 BK PIC X(2).
          05 BD PIC X(4).
       WORKING-STORAGE SECTION.
       01 SA PIC XX.
       01 SB PIC XX.
       01 AT-END PIC X.
       01 LINE-OUT PIC X(60).
       01 P PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-LOGIC-ERROR.
       H-P.
           DISPLAY "DECLARATIVE " SA.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT A
           MOVE "K1AAAA" TO AREC
           WRITE AREC
           ROLLBACK
           OPEN INPUT B
           DISPLAY "1 B " SB
           CLOSE B
           OPEN OUTPUT A
           DISPLAY "1 A " SA
           MOVE "K1AAAA" TO AREC
           WRITE AREC
           MOVE "K2BBBB" TO AREC
           WRITE AREC
           MOVE "K3CCCC" TO AREC
           WRITE AREC
           COMMIT
           MOVE "K4DDDD" TO AREC
           WRITE AREC
           CLOSE A
           ROLLBACK
           OPEN INPUT B
           DISPLAY "2 B " SB
           MOVE "K5EEEE" TO AREC
           WRITE AREC
           DISPLAY "2 WRITE " SA
           CLOSE A
           COMMIT
           PERFORM SHOW-FILE
           OPEN EXTEND A
           MOVE "K6FFFF" TO AREC
           WRITE AREC
           ROLLBACK
           OPEN INPUT B
           DISPLAY "3 B " SB
           CLOSE B
           PERFORM SHOW-FILE
           OPEN INPUT A
           READ A
           DISPLAY "4 READ " AREC
           COMMIT
           READ A
           DISPLAY "4 READ " AREC
           CLOSE A
           ROLLBACK
           OPEN INPUT B
           DISPLAY "4 B " SB
           READ A
           DISPLAY "4 READ AFTER ROLLBACK " AREC " " SA
           CLOSE A
           OPEN OUTPUT A
           MOVE "K9IIII" TO AREC
           WRITE AREC
           ROLLBACK
           READ A
           DISPLAY "5 READ AFTER ROLLBACK " AREC " " SA
           REWRITE AREC
           DISPLAY "5 REWRITE " SA
           CLOSE A
           OPEN I-O A
           COMMIT
           READ A
           MOVE "ZZZZ" TO AD
           REWRITE AREC
           CLOSE A
           ROLLBACK
           READ A
           DISPLAY "6 READ AFTER ROLLBACK " AREC " " SA
           MOVE "YYYY" TO AD
           REWRITE AREC
           DISPLAY "6 REWRITE " SA
           CLOSE A
           COMMIT
           PERFORM SHOW-FILE
           OPEN INPUT A
           CLOSE A
           ROLLBACK
           OPEN INPUT B
           DISPLAY "7 B " SB
           CLOSE B
           OPEN EXTEND A
           COMMIT
           MOVE "K7GGGG" TO AREC
           WRITE AREC
           CLOSE A
           ROLLBACK
           MOVE "K6HHHH" TO AREC
           WRITE AREC
           DISPLAY "8 WRITE " SA
           CLOSE A
           COMMIT
           PERFORM SHOW-FILE
           OPEN INPUT A
           MOVE "N" TO AT-END
           PERFORM UNTIL AT-END = "Y"
               READ A
                   AT END MOVE "Y" TO AT-END
               END-READ
           END-PERFORM
           COMMIT
           CLOSE A
           ROLLBACK
           READ A
           DISPLAY "9 READ " SA
           CLOSE A
           STOP RUN.
       SHOW-FILE.
           MOVE SPACES TO LINE-OUT
           MOVE 1 TO P
           MOVE "N" TO AT-END
           OPEN INPUT B
           PERFORM UNTIL AT-END = "Y"
               READ B
                   AT END MOVE "Y" TO AT-END
                   NOT AT END
                       STRING BREC " " DELIMITED BY SIZE INTO LINE-OUT WITH POINTER P
               END-READ
           END-PERFORM
           CLOSE B
           DISPLAY LINE-OUT.
