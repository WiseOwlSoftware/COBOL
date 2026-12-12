      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_6_4_2_1_1-1
      *> rules: [1985-GR-IV.6.4.2.1.1-1]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1 GR1 (Conditional Statements and Sentences).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           IF X = 1
               DISPLAY "IF-TRUE"
           ELSE
               DISPLAY "IF-FALSE".
           EVALUATE X
               WHEN 1 DISPLAY "EVAL-ONE"
               WHEN OTHER DISPLAY "EVAL-OTHER".
           EXIT PROGRAM.
       END PROGRAM CONDST.
      *>--- test
      *> id: g85_x04
      *> rules: [1985-GR-IV.6.4.2.1.1-1]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR1 (1985-GR-IV.6.4.2.1.1-1). A refusal. 'A
      *> conditional statement is one of the following' lists an
      *> EVALUATE statement (a conditional phrase is one of the listed
      *> phrases), and an imperative statement 'is a conditional
      *> statement that is delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 10 of the program below writes an
      *> EVALUATE statement without its scope terminator as
      *> imperative-statement-1 of an inline PERFORM (§1985:VI.6.21.2),
      *> where only imperative statements may stand; that is the
      *> program's only fault. WiseOwl refuses line 10 at 85 with
      *> COBOL2796; a compiler that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               EVALUATE N WHEN 1 DISPLAY "W"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x05
      *> rules: [1985-GR-IV.6.4.2.1.1-1]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR1 (1985-GR-IV.6.4.2.1.1-1). A refusal. 'A
      *> conditional statement is one of the following' lists an IF
      *> statement (a conditional phrase is one of the listed phrases),
      *> and an imperative statement 'is a conditional statement that
      *> is delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 10 of the program below writes an
      *> IF statement without its scope terminator as
      *> imperative-statement-1 of an inline PERFORM (§1985:VI.6.21.2),
      *> where only imperative statements may stand; that is the
      *> program's only fault. WiseOwl refuses line 10 at 85 with
      *> COBOL2796; a compiler that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               IF N = 1 DISPLAY "T"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x06
      *> rules: [1985-GR-IV.6.4.2.1.1-1]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR1 (1985-GR-IV.6.4.2.1.1-1). A refusal. 'A
      *> conditional statement is one of the following' lists a SEARCH
      *> statement (a conditional phrase is one of the listed phrases),
      *> and an imperative statement 'is a conditional statement that
      *> is delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 12 of the program below writes a
      *> SEARCH statement without its scope terminator as
      *> imperative-statement-1 of an inline PERFORM (§1985:VI.6.21.2),
      *> where only imperative statements may stand; that is the
      *> program's only fault. WiseOwl refuses line 12 at 85 with
      *> COBOL2796; a compiler that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  TE PIC X OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           SET IX TO 1.
           PERFORM
               SEARCH TE AT END DISPLAY "A"
                   WHEN TE (IX) = "Y" DISPLAY "Y"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x07
      *> rules: [1985-GR-IV.6.4.2.1.1-1]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR1 (1985-GR-IV.6.4.2.1.1-1). A refusal. 'A
      *> conditional statement is one of the following' lists a RETURN
      *> statement (a conditional phrase is one of the listed phrases),
      *> and an imperative statement 'is a conditional statement that
      *> is delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 25 of the program below writes a
      *> RETURN statement without its scope terminator as
      *> imperative-statement-1 of an inline PERFORM (§1985:VI.6.21.2),
      *> where only imperative statements may stand; that is the
      *> program's only fault. WiseOwl refuses line 25 at 85 with
      *> COBOL2796; a compiler that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X07.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WK ASSIGN TO "G85X07W".
       DATA DIVISION.
       FILE SECTION.
       SD  WK.
       01  WREC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           SORT WK ON ASCENDING KEY WREC
               INPUT PROCEDURE IS IN-SEC
               OUTPUT PROCEDURE IS OUT-SEC.
           STOP RUN.
       IN-SEC SECTION.
       I0.
           MOVE "AAAA" TO WREC.
           RELEASE WREC.
       OUT-SEC SECTION.
       O0.
           PERFORM
               RETURN WK AT END DISPLAY "A"
           END-PERFORM.
      *>--- test
      *> id: g85_x36
      *> rules: [1985-GR-IV.6.4.2.1.1-1]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1 GR1 (1985-GR-IV.6.4.2.1.1-1). An output
      *> test, the accepted half of the row: each listed statement
      *> (EVALUATE, IF, SEARCH, RETURN), delimited by its explicit
      *> scope terminator, is an imperative statement
      *> (§1985:IV.6.4.2.3.1) and stands as imperative-statement-1 of
      *> an inline PERFORM. Derived: N = 2 selects WHEN 2 and the IF's
      *> true branch; TE (2) = Y is found; RETURN delivers AAAA, BBBB,
      *> then takes AT END. The refusal cases g85_x04 to g85_x07 are
      *> the other half.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X36.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WK ASSIGN TO "G85X36W".
       DATA DIVISION.
       FILE SECTION.
       SD  WK.
       01  WREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  W PIC X(4).
       01  TBL.
           05  TE PIC X OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           MOVE "XYZ" TO TBL.
           PERFORM
               EVALUATE N
                   WHEN 1 DISPLAY "EVALUATE 1"
                   WHEN 2 DISPLAY "EVALUATE 2"
               END-EVALUATE
               IF N = 2 DISPLAY "IF TRUE" ELSE DISPLAY "IF FALSE"
               END-IF
               SET IX TO 1
               SEARCH TE AT END DISPLAY "SEARCH AT END"
                   WHEN TE (IX) = "Y" DISPLAY "SEARCH FOUND Y"
               END-SEARCH
           END-PERFORM.
           SORT WK ON ASCENDING KEY WREC
               INPUT PROCEDURE IS IN-SEC
               OUTPUT PROCEDURE IS OUT-SEC.
           DISPLAY "END".
           EXIT PROGRAM.
       IN-SEC SECTION.
       I0.
           MOVE "BBBB" TO WREC.
           RELEASE WREC.
           MOVE "AAAA" TO WREC.
           RELEASE WREC.
       OUT-SEC SECTION.
       O0.
           PERFORM 3 TIMES
               RETURN WK INTO W AT END MOVE "*EOF" TO W
               END-RETURN
               DISPLAY "RETURN " W
           END-PERFORM.
       END PROGRAM G85X36.
      *>--- test
      *> id: 1985-GR-IV_6_4_2_1_1-2
      *> rules: [1985-GR-IV.6.4.2.1.1-2]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1 GR2 (Conditional Statements and Sentences).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDRD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO TESTFILE
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           LABEL RECORDS ARE STANDARD.
       01  R PIC X(10).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           READ F
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY "RECORD"
           END-READ.
           DISPLAY "DONE".
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM CONDRD.
      *>--- test
      *> id: g85_x08
      *> rules: [1985-GR-IV.6.4.2.1.1-2, 1985-GR-IV.6.4.2.1.1.1-1]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR2 (1985-GR-IV.6.4.2.1.1-2) and
      *> §1985:IV.6.4.2.1.1.1 GR1 (1985-GR-IV.6.4.2.1.1.1-1). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a READ statement with the AT END phrase (a conditional
      *> phrase is one of the listed phrases), and an imperative
      *> statement 'is a conditional statement that is delimited by its
      *> explicit scope terminator' (§1985:IV.6.4.2.3.1). Line 21 of
      *> the program below writes a READ statement with the AT END
      *> phrase without its scope terminator as imperative-statement-1
      *> of an inline PERFORM (§1985:VI.6.21.2), where only imperative
      *> statements may stand; that is the program's only fault.
      *> WiseOwl refuses line 21 at 85 with COBOL2796; a compiler that
      *> accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X08.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "G85X08S".
       DATA DIVISION.
       FILE SECTION.
       FD  SF LABEL RECORDS ARE STANDARD.
       01  SREC PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SF.
       D-PARA.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               READ SF AT END DISPLAY "R"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x09
      *> rules: [1985-GR-IV.6.4.2.1.1-2, 1985-GR-IV.6.4.2.1.1.1-1]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR2 (1985-GR-IV.6.4.2.1.1-2) and
      *> §1985:IV.6.4.2.1.1.1 GR1 (1985-GR-IV.6.4.2.1.1.1-1). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a READ statement with the NOT AT END phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 21 of the program below writes a
      *> READ statement with the NOT AT END phrase without its scope
      *> terminator as imperative-statement-1 of an inline PERFORM
      *> (§1985:VI.6.21.2), where only imperative statements may stand;
      *> that is the program's only fault. WiseOwl refuses line 21 at
      *> 85 with COBOL2796; a compiler that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X09.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "G85X09S".
       DATA DIVISION.
       FILE SECTION.
       FD  SF LABEL RECORDS ARE STANDARD.
       01  SREC PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SF.
       D-PARA.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               READ SF NOT AT END DISPLAY "R"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x37
      *> rules: [1985-GR-IV.6.4.2.1.1-2, 1985-GR-IV.6.4.2.1.1.1-1]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1 GR2 (1985-GR-IV.6.4.2.1.1-2) and
      *> §1985:IV.6.4.2.1.1.1 GR1 (1985-GR-IV.6.4.2.1.1.1-1). An output
      *> test, the accepted half: a READ with each of AT END, NOT AT
      *> END, INVALID KEY and NOT INVALID KEY, delimited by END-READ,
      *> is an imperative statement and stands as
      *> imperative-statement-1 of an inline PERFORM. Derived: SF holds
      *> one record R001 (NOT AT END, then AT END); XF holds K001/D001
      *> (K001 NOT INVALID KEY, K009 INVALID KEY). The declarative USE
      *> AFTER STANDARD ERROR procedure makes the phrase-less and
      *> NOT-only statements legal (§1985:VII.4.4.3 SR2 and its
      *> siblings require AT END or INVALID KEY otherwise); no
      *> exception occurs, so DECLARATIVE is never displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X37.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "G85X37S".
           SELECT XF ASSIGN TO "G85X37X"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  SF LABEL RECORDS ARE STANDARD.
       01  SREC PIC X(4).
       FD  XF LABEL RECORDS ARE STANDARD.
       01  XREC.
           05  XKEY PIC X(4).
           05  XDAT PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SF XF.
       D-PARA.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P0.
           OPEN OUTPUT SF XF.
           MOVE "R001" TO SREC.
           WRITE SREC.
           MOVE "K001" TO XKEY.
           MOVE "D001" TO XDAT.
           WRITE XREC.
           CLOSE SF XF.
           OPEN INPUT SF XF.
           PERFORM
               READ SF NOT AT END DISPLAY "NOT AT END " SREC
               END-READ
               READ SF AT END DISPLAY "AT END"
               END-READ
               MOVE "K001" TO XKEY
               READ XF
                   NOT INVALID KEY DISPLAY "NOT INVALID KEY " XDAT
               END-READ
               MOVE "K009" TO XKEY
               READ XF INVALID KEY DISPLAY "INVALID KEY"
               END-READ
           END-PERFORM.
           CLOSE SF XF.
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM G85X37.
      *>--- test
      *> id: g85_x10
      *> rules: [1985-GR-IV.6.4.2.1.1-2, 1985-GR-IV.6.4.2.1.1.1-2]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR2 (1985-GR-IV.6.4.2.1.1-2) and
      *> §1985:IV.6.4.2.1.1.1 GR2 (1985-GR-IV.6.4.2.1.1.1-2). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a READ statement with the INVALID KEY phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 26 of the program below writes a
      *> READ statement with the INVALID KEY phrase without its scope
      *> terminator as imperative-statement-1 of an inline PERFORM
      *> (§1985:VI.6.21.2), where only imperative statements may stand;
      *> that is the program's only fault. WiseOwl refuses line 26 at
      *> 85 with COBOL2796; a compiler that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X10.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85X10X"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  XF LABEL RECORDS ARE STANDARD.
       01  XREC.
           05  XKEY PIC X(4).
           05  XDAT PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON XF.
       D-PARA.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               READ XF INVALID KEY DISPLAY "R"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x11
      *> rules: [1985-GR-IV.6.4.2.1.1-2, 1985-GR-IV.6.4.2.1.1.1-2]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR2 (1985-GR-IV.6.4.2.1.1-2) and
      *> §1985:IV.6.4.2.1.1.1 GR2 (1985-GR-IV.6.4.2.1.1.1-2). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a READ statement with the NOT INVALID KEY phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 26 of the program below writes a
      *> READ statement with the NOT INVALID KEY phrase without its
      *> scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 26 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X11.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85X11X"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  XF LABEL RECORDS ARE STANDARD.
       01  XREC.
           05  XKEY PIC X(4).
           05  XDAT PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON XF.
       D-PARA.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               READ XF NOT INVALID KEY DISPLAY "R"
           END-PERFORM.
           STOP RUN.
