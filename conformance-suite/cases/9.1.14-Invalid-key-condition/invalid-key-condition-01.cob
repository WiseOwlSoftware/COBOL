      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c11_invalid_key_ec_set
      *> rules: [GR-9.1.14-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:9.1.14 1) — invalid key: I-O status set and, if enabled,
      *>   EC-I-O-INVALID-KEY set to exist
      *> Rule: "The I-O status of the file connector associated with the
      *>   statement is set to a value indicating the invalid key
      *>   condition as described in 9.1.13.5, Invalid key condition
      *>   with unsuccessful completion, and, if enabled, the
      *>   EC-I-O-INVALID-KEY exception condition is set to exist."
      *>   cite.py --check 9.1.14 "and, if enabled, the
      *>   EC-I-O-INVALID-KEY exception condition is set to exist"
      *>   -> OK  §2023:9.1.14 1)  (Invalid key condition)
      *>   cite.py --check 9.1.14 "If the INVALID KEY phrase is
      *>   specified in the input-output statement, any applicable
      *>   exception processing statements are not executed, and
      *>   control is transferred to the imperative-statement specified
      *>   in the INVALID KEY phrase" -> OK  §2023:9.1.14 2)
      *>   cite.py --check 9.1.14 "If the INVALID KEY phrase is not
      *>   specified in the input-output statement, any applicable
      *>   exception processing statements are executed"
      *>   -> OK  §2023:9.1.14 3)
      *>   cite.py --check 14.6.13.1.1 "the last exception status is
      *>   set to indicate that exception condition"
      *>   -> OK  §2023:14.6.13.1.1   (General)
      *>   cite.py --check 15.33.3 "A 31-character, left-justified,
      *>   alphanumeric character string that is the exception-name"
      *>   -> OK  §2023:15.33.3 RV1  (Returned value rule)
      *> Checking for EC-I-O-INVALID-KEY is enabled by the >>TURN below.
      *> Derivation (the name is 18 characters, padded to 31):
      *>   W1=00                first WRITE of K1 succeeds.
      *>   PHRASE ST=22         duplicate WRITE, INVALID KEY written:
      *>   PHRASE EC=[...]      status 22 and, before the phrase runs,
      *>                        EC-I-O-INVALID-KEY exists, so it is the
      *>                        last exception status; the USE
      *>                        procedure is NOT executed (item 2).
      *>   USE ST=23            random READ of absent K9, no phrase:
      *>   USE EC=[...]         status 23, the condition exists, and the
      *>                        applicable USE procedure runs (item 3).
      *>   AFTER-READ           control returns to the end of the READ.
       >>TURN EC-I-O-INVALID-KEY CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C11K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-IX ASSIGN TO "L1C11K.IDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS IX-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-IX.
       01 IX-REC.
          05 IX-KEY  PIC XX.
          05 IX-DATA PIC X(3).
       WORKING-STORAGE SECTION.
       01 IX-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IX-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F-IX.
       IX-ERR-P.
           DISPLAY "USE ST=" IX-ST.
           DISPLAY "USE EC=[" FUNCTION EXCEPTION-STATUS "]".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F-IX.
           MOVE "K1ONE" TO IX-REC.
           WRITE IX-REC.
           DISPLAY "W1=" IX-ST.
           MOVE "K1DUP" TO IX-REC.
           WRITE IX-REC
               INVALID KEY
                   DISPLAY "PHRASE ST=" IX-ST
                   DISPLAY "PHRASE EC=[" FUNCTION EXCEPTION-STATUS "]"
           END-WRITE.
           CLOSE F-IX.
           OPEN INPUT F-IX.
           MOVE "K9" TO IX-KEY.
           READ F-IX.
           DISPLAY "AFTER-READ".
           CLOSE F-IX.
           GOBACK.
       END PROGRAM L1C11K.
      *>--- test
      *> id: l1c11_invalid_key_no_phrase_no_use
      *> rules: [GR-9.1.14-1, GR-9.1.14-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:9.1.14 1) and 4) — invalid key with no INVALID KEY phrase
      *>   and no applicable exception processing statement; phrase
      *>   ignored when no invalid key condition exists
      *> Rules: "The I-O status of the file connector associated with
      *>   the statement is set to a value indicating the invalid key
      *>   condition as described in 9.1.13.5" and "If the INVALID KEY
      *>   phrase is not specified in the input-output statement and
      *>   there are no applicable exception processing statements,
      *>   control is transferred to the end of the input-output
      *>   statement." and "If the invalid key condition does not exist
      *>   after the execution of the input-output operation specified
      *>   by an input-output statement, the INVALID KEY phrase is
      *>   ignored, if specified."
      *>   cite.py --check 9.1.14 "The I-O status of the file connector
      *>   associated with the statement is set to a value indicating
      *>   the invalid key condition" -> OK  §2023:9.1.14 1)
      *>   cite.py --check 9.1.14 "If the INVALID KEY phrase is not
      *>   specified in the input-output statement and there are no
      *>   applicable exception processing statements, control is
      *>   transferred to the end of the input-output statement"
      *>   -> OK  §2023:9.1.14 4)  (Invalid key condition)
      *>   cite.py --check 9.1.14 "If the invalid key condition does not
      *>   exist after the execution of the input-output operation
      *>   specified by an input-output statement, the INVALID KEY
      *>   phrase is ignored, if specified"
      *>   -> OK  §2023:9.1.14 4)  (printed after item 4)
      *>   cite.py --check 9.1.14 "If the I-O status indicates a
      *>   successful completion, control is transferred to the end of
      *>   the input-output statement or to the imperative-statement
      *>   specified in the NOT INVALID KEY phrase if it is specified"
      *>   -> OK  §2023:9.1.14 2)  (second list)
      *>   cite.py --check 9.1.13.5 "to write a record that would create
      *>   a duplicate prime record key in a physical indexed file"
      *>   -> OK  §2023:9.1.13.5 GR2b   (status 22)
      *>   cite.py --check 9.1.13.5 "an attempt is made to randomly
      *>   access a record that does not exist in the physical file"
      *>   -> OK  §2023:9.1.13.5 3) a)   (status 23)
      *> The program has NO DECLARATIVES and no exception-checking
      *> PERFORM, so no applicable exception processing statement
      *> exists (§2023:9.1.12: cite.py --check 9.1.12 "Statements in a
      *> file-exception or exception-name format of a USE declarative"
      *> -> OK §2023:9.1.12 GR2). Each failing statement below has no phrase,
      *> so control reaches the DISPLAY that follows it.
      *> Derivation:
      *>   W1=00       first WRITE of key K1 succeeds.
      *>   W-DUP=22    second WRITE of K1: duplicate prime key, status
      *>               22, control to the next statement.
      *>   R-MISS=23   random READ of absent K9: status 23.
      *>   RW-MISS=23  REWRITE of absent K9: status 23.
      *>   D-MISS=23   DELETE of absent K9: status 23.
      *>   S-MISS=23   START KEY = absent K9: status 23.
      *>   W2=00       WRITE of K2 with INVALID KEY: no invalid key, so
      *>               the phrase is ignored ("W2-INV" never appears).
      *>   R-NOTINV    READ of K1 succeeds: the NOT INVALID KEY
      *>   R-OK=00     imperative runs, the INVALID KEY one does not.
      *>   R-VAL=K1ONE the record read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C11J.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-IX ASSIGN TO "L1C11J.IDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS IX-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-IX.
       01 IX-REC.
          05 IX-KEY  PIC XX.
          05 IX-DATA PIC X(3).
       WORKING-STORAGE SECTION.
       01 IX-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F-IX.
           MOVE "K1ONE" TO IX-REC.
           WRITE IX-REC.
           DISPLAY "W1=" IX-ST.
           MOVE "K1DUP" TO IX-REC.
           WRITE IX-REC.
           DISPLAY "W-DUP=" IX-ST.
           CLOSE F-IX.
           OPEN I-O F-IX.
           MOVE "K9" TO IX-KEY.
           READ F-IX.
           DISPLAY "R-MISS=" IX-ST.
           MOVE "K9NEW" TO IX-REC.
           REWRITE IX-REC.
           DISPLAY "RW-MISS=" IX-ST.
           MOVE "K9" TO IX-KEY.
           DELETE F-IX RECORD.
           DISPLAY "D-MISS=" IX-ST.
           MOVE "K9" TO IX-KEY.
           START F-IX KEY IS EQUAL TO IX-KEY.
           DISPLAY "S-MISS=" IX-ST.
           MOVE "K2TWO" TO IX-REC.
           WRITE IX-REC
               INVALID KEY DISPLAY "W2-INV"
           END-WRITE.
           DISPLAY "W2=" IX-ST.
           MOVE "K1" TO IX-KEY.
           READ F-IX
               INVALID KEY DISPLAY "R-INV"
               NOT INVALID KEY DISPLAY "R-NOTINV"
           END-READ.
           DISPLAY "R-OK=" IX-ST.
           DISPLAY "R-VAL=" IX-REC.
           CLOSE F-IX.
           GOBACK.
       END PROGRAM L1C11J.
      *>--- test
      *> id: l1_delete_invalid_key_transfer
      *> rules: [GR-9.1.14-2, GR-9.1.14-3, GR-9.1.14-L2.1, GR-9.1.14-L2.2, GR-14.9.10.4-11]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO 14.9.10.4 GR11 - transfer of control after a DELETE RECORD
      *> depends on the presence or absence of the optional INVALID KEY
      *> and NOT INVALID KEY phrases "as specified in 9.1.14, Invalid
      *> key condition". All four 9.1.14 arms are exercised on a
      *> relative file in ACCESS RANDOM (14.9.10.3 SR2 forbids the
      *> phrases in sequential access mode, so random is the only legal
      *> carrier), with a USE AFTER STANDARD ERROR declarative standing
      *> in for "any applicable exception processing statements"
      *> (9.1.12 item 2); its DISPLAY is the observable for whether
      *> exception processing ran.
      *>  A  invalid key condition + INVALID KEY written (9.1.14 item
      *>     2): imp-1 runs and the applicable exception processing
      *>     statements are NOT executed - "INV=23", no "D=" line.
      *>  B  no invalid key condition, successful completion (9.1.14
      *>     not-exists item 2): control goes to the NOT INVALID KEY
      *>     imperative - "NOTINV=00"; INVALID KEY is ignored.
      *>  C  invalid key condition with NO INVALID KEY phrase (9.1.14
      *>     item 3): exception processing IS executed - "D=23" - and
      *>     the NOT INVALID KEY imperative is not taken, because
      *>     not-exists item 2 runs it only on SUCCESSFUL completion.
      *>  D  an unsuccessful completion that is NOT an invalid key
      *>     condition ('49' - 9.1.13.7 item 9; the open mode is not
      *>     I-O, 14.9.10.4 GR1) with INVALID KEY written (9.1.14
      *>     not-exists item 1): the phrase does NOT cover it, so imp-1
      *>     must not run and exception processing must - "D=49"
      *>     appears and "INV-D" does not. This is the arm a blanket
      *>     phrase-suppression gets wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DEL04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1del04.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-K
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       01 WS-K  PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-PARA.
           DISPLAY "D=" WS-ST.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           OPEN OUTPUT F
           MOVE 1 TO WS-K
           MOVE "ONE" TO F-REC
           WRITE F-REC
           MOVE 2 TO WS-K
           MOVE "TWO" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN I-O F
      *> A - key 9 is in no record: the invalid key condition, with the
      *> INVALID KEY phrase written.
           MOVE 9 TO WS-K
           DELETE F RECORD
               INVALID KEY DISPLAY "INV=" WS-ST
               NOT INVALID KEY DISPLAY "NOTINV-A"
           END-DELETE
      *> B - key 1 exists: successful, so NOT INVALID KEY is taken.
           MOVE 1 TO WS-K
           DELETE F RECORD
               INVALID KEY DISPLAY "INV-B"
               NOT INVALID KEY DISPLAY "NOTINV=" WS-ST
           END-DELETE
      *> C - the invalid key condition again, with NO INVALID KEY.
           MOVE 9 TO WS-K
           DELETE F RECORD
               NOT INVALID KEY DISPLAY "NOTINV-C"
           END-DELETE
           DISPLAY "C=" WS-ST
      *> D - '49': unsuccessful but NOT an invalid key condition, with
      *> the INVALID KEY phrase written.
           CLOSE F
           OPEN INPUT F
           MOVE 2 TO WS-K
           DELETE F RECORD
               INVALID KEY DISPLAY "INV-D"
           END-DELETE
           DISPLAY "E=" WS-ST
           CLOSE F
           EXIT PROGRAM.
       END PROGRAM L1DEL04.
