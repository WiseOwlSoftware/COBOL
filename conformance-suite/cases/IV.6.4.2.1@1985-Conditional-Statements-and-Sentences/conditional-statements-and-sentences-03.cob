      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_x21
      *> rules: [1985-GR-IV.6.4.2.1.1-4, 1985-GR-IV.6.4.2.1.1.1-2]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR4 (1985-GR-IV.6.4.2.1.1-4) and
      *> §1985:IV.6.4.2.1.1.1 GR2 (1985-GR-IV.6.4.2.1.1.1-2). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a START statement with the NOT INVALID KEY phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 26 of the program below writes a
      *> START statement with the NOT INVALID KEY phrase without its
      *> scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 26 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X21.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85X21X"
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
               START XF NOT INVALID KEY DISPLAY "K"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x39
      *> rules: [1985-GR-IV.6.4.2.1.1-4, 1985-GR-IV.6.4.2.1.1.1-2]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1 GR4 (1985-GR-IV.6.4.2.1.1-4) and
      *> §1985:IV.6.4.2.1.1.1 GR2 (1985-GR-IV.6.4.2.1.1.1-2). An output
      *> test, the accepted half: DELETE, READ, REWRITE, START and
      *> WRITE, each with INVALID KEY and with NOT INVALID KEY and
      *> delimited by its explicit scope terminator, stand as
      *> imperative-statement-1 of inline PERFORMs (dynamic access).
      *> Derived: K001 is written, its duplicate is INVALID KEY; K003
      *> is written without a phrase; K002 never exists (READ, START,
      *> REWRITE INVALID KEY); REWRITE K001 replaces D001 by NEW1,
      *> which the re-read shows; K003 is deleted once, the second
      *> DELETE is INVALID KEY. The declarative USE AFTER STANDARD
      *> ERROR procedure makes the phrase-less and NOT-only statements
      *> legal (§1985:VII.4.4.3 SR2 and its siblings require AT END or
      *> INVALID KEY otherwise); no exception occurs, so DECLARATIVE is
      *> never displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X39.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85X39X"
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
           OPEN OUTPUT XF.
           MOVE "K001" TO XKEY.
           MOVE "D001" TO XDAT.
           PERFORM
               WRITE XREC NOT INVALID KEY DISPLAY "WRITE NOT IK"
               END-WRITE
               WRITE XREC INVALID KEY DISPLAY "WRITE IK"
               END-WRITE
           END-PERFORM.
           MOVE "K003" TO XKEY.
           MOVE "D003" TO XDAT.
           WRITE XREC.
           CLOSE XF.
           OPEN I-O XF.
           PERFORM
               MOVE "K001" TO XKEY
               READ XF NOT INVALID KEY DISPLAY "READ NOT IK " XDAT
               END-READ
               MOVE "K002" TO XKEY
               READ XF INVALID KEY DISPLAY "READ IK"
               END-READ
               MOVE "K002" TO XKEY
               START XF INVALID KEY DISPLAY "START IK"
               END-START
               MOVE "K001" TO XKEY
               START XF NOT INVALID KEY DISPLAY "START NOT IK"
               END-START
               MOVE "NEW1" TO XDAT
               REWRITE XREC NOT INVALID KEY DISPLAY "REWRITE NOT IK"
               END-REWRITE
               MOVE "K002" TO XKEY
               REWRITE XREC INVALID KEY DISPLAY "REWRITE IK"
               END-REWRITE
               MOVE "K001" TO XKEY
               READ XF NOT INVALID KEY DISPLAY "REREAD " XDAT
               END-READ
               MOVE "K003" TO XKEY
               DELETE XF NOT INVALID KEY DISPLAY "DELETE NOT IK"
               END-DELETE
               DELETE XF INVALID KEY DISPLAY "DELETE IK"
               END-DELETE
           END-PERFORM.
           CLOSE XF.
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM G85X39.
      *>--- test
      *> id: 1985-GR-IV_6_4_2_1_1-5
      *> rules: [1985-GR-IV.6.4.2.1.1-5]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1 GR5 (Conditional Statements and Sentences).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIZEERR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9 VALUE 9.
       01  X-E PIC X.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO X ON SIZE ERROR DISPLAY "SIZE ERROR".
           MOVE X TO X-E
           DISPLAY X-E.
           EXIT PROGRAM.
       END PROGRAM SIZEERR.
      *>--- test
      *> id: g85_x22
      *> rules: [1985-GR-IV.6.4.2.1.1-5, 1985-GR-IV.6.4.2.1.1.1-4]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR5 (1985-GR-IV.6.4.2.1.1-5) and
      *> §1985:IV.6.4.2.1.1.1 GR4 (1985-GR-IV.6.4.2.1.1.1-4). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists an ADD statement with the ON SIZE ERROR phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 10 of the program below writes an
      *> ADD statement with the ON SIZE ERROR phrase without its scope
      *> terminator as imperative-statement-1 of an inline PERFORM
      *> (§1985:VI.6.21.2), where only imperative statements may stand;
      *> that is the program's only fault. WiseOwl refuses line 10 at
      *> 85 with COBOL2796; a compiler that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X22.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               ADD 1 TO N ON SIZE ERROR DISPLAY "S"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x23
      *> rules: [1985-GR-IV.6.4.2.1.1-5, 1985-GR-IV.6.4.2.1.1.1-4]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR5 (1985-GR-IV.6.4.2.1.1-5) and
      *> §1985:IV.6.4.2.1.1.1 GR4 (1985-GR-IV.6.4.2.1.1.1-4). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists an ADD statement with the NOT ON SIZE ERROR phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 10 of the program below writes an
      *> ADD statement with the NOT ON SIZE ERROR phrase without its
      *> scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 10 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               ADD 1 TO N NOT ON SIZE ERROR DISPLAY "S"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x24
      *> rules: [1985-GR-IV.6.4.2.1.1-5, 1985-GR-IV.6.4.2.1.1.1-4]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR5 (1985-GR-IV.6.4.2.1.1-5) and
      *> §1985:IV.6.4.2.1.1.1 GR4 (1985-GR-IV.6.4.2.1.1.1-4). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a COMPUTE statement with the ON SIZE ERROR phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 10 of the program below writes a
      *> COMPUTE statement with the ON SIZE ERROR phrase without its
      *> scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 10 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X24.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               COMPUTE N = N + 1 ON SIZE ERROR DISPLAY "S"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x25
      *> rules: [1985-GR-IV.6.4.2.1.1-5, 1985-GR-IV.6.4.2.1.1.1-4]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR5 (1985-GR-IV.6.4.2.1.1-5) and
      *> §1985:IV.6.4.2.1.1.1 GR4 (1985-GR-IV.6.4.2.1.1.1-4). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a COMPUTE statement with the NOT ON SIZE ERROR phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 10 of the program below writes a
      *> COMPUTE statement with the NOT ON SIZE ERROR phrase without
      *> its scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 10 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X25.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               COMPUTE N = N + 1 NOT ON SIZE ERROR DISPLAY "S"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x26
      *> rules: [1985-GR-IV.6.4.2.1.1-5, 1985-GR-IV.6.4.2.1.1.1-4]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR5 (1985-GR-IV.6.4.2.1.1-5) and
      *> §1985:IV.6.4.2.1.1.1 GR4 (1985-GR-IV.6.4.2.1.1.1-4). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a DIVIDE statement with the ON SIZE ERROR phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 10 of the program below writes a
      *> DIVIDE statement with the ON SIZE ERROR phrase without its
      *> scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 10 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X26.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               DIVIDE 2 INTO N ON SIZE ERROR DISPLAY "S"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x27
      *> rules: [1985-GR-IV.6.4.2.1.1-5, 1985-GR-IV.6.4.2.1.1.1-4]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR5 (1985-GR-IV.6.4.2.1.1-5) and
      *> §1985:IV.6.4.2.1.1.1 GR4 (1985-GR-IV.6.4.2.1.1.1-4). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a DIVIDE statement with the NOT ON SIZE ERROR phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 10 of the program below writes a
      *> DIVIDE statement with the NOT ON SIZE ERROR phrase without its
      *> scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 10 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X27.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               DIVIDE 2 INTO N NOT ON SIZE ERROR DISPLAY "S"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x28
      *> rules: [1985-GR-IV.6.4.2.1.1-5, 1985-GR-IV.6.4.2.1.1.1-4]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR5 (1985-GR-IV.6.4.2.1.1-5) and
      *> §1985:IV.6.4.2.1.1.1 GR4 (1985-GR-IV.6.4.2.1.1.1-4). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a MULTIPLY statement with the ON SIZE ERROR phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 10 of the program below writes a
      *> MULTIPLY statement with the ON SIZE ERROR phrase without its
      *> scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 10 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X28.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               MULTIPLY 2 BY N ON SIZE ERROR DISPLAY "S"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x29
      *> rules: [1985-GR-IV.6.4.2.1.1-5, 1985-GR-IV.6.4.2.1.1.1-4]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR5 (1985-GR-IV.6.4.2.1.1-5) and
      *> §1985:IV.6.4.2.1.1.1 GR4 (1985-GR-IV.6.4.2.1.1.1-4). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a MULTIPLY statement with the NOT ON SIZE ERROR phrase
      *> (a conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 10 of the program below writes a
      *> MULTIPLY statement with the NOT ON SIZE ERROR phrase without
      *> its scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 10 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X29.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               MULTIPLY 2 BY N NOT ON SIZE ERROR DISPLAY "S"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x30
      *> rules: [1985-GR-IV.6.4.2.1.1-5, 1985-GR-IV.6.4.2.1.1.1-4]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR5 (1985-GR-IV.6.4.2.1.1-5) and
      *> §1985:IV.6.4.2.1.1.1 GR4 (1985-GR-IV.6.4.2.1.1.1-4). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a SUBTRACT statement with the ON SIZE ERROR phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 10 of the program below writes a
      *> SUBTRACT statement with the ON SIZE ERROR phrase without its
      *> scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 10 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X30.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               SUBTRACT 1 FROM N ON SIZE ERROR DISPLAY "S"
           END-PERFORM.
           STOP RUN.
