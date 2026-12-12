      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_6_4_2_1_1-3
      *> rules: [1985-GR-IV.6.4.2.1.1-3]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1 GR3 (Conditional Statements and Sentences).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the triage of the
      *> drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDWR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "IFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 IKEY  PIC X(4).
           05 IDATA PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE.
           MOVE "0001" TO IKEY.
           MOVE "A" TO IDATA.
           WRITE IREC INVALID KEY DISPLAY "BAD1"
               NOT INVALID KEY DISPLAY "OK1" DISPLAY "OK1B".
           MOVE "0001" TO IKEY.
           MOVE "B" TO IDATA.
           WRITE IREC INVALID KEY DISPLAY "DUP2" DISPLAY "DUP2B"
               NOT INVALID KEY DISPLAY "OK2" DISPLAY "OK2B".
           DISPLAY "END".
           CLOSE IFILE.
           EXIT PROGRAM.
       END PROGRAM CONDWR.
      *>--- test
      *> id: g85_x12
      *> rules: [1985-GR-IV.6.4.2.1.1-3, 1985-GR-IV.6.4.2.1.1.1-2]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR3 (1985-GR-IV.6.4.2.1.1-3) and
      *> §1985:IV.6.4.2.1.1.1 GR2 (1985-GR-IV.6.4.2.1.1.1-2). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a WRITE statement with the INVALID KEY phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 26 of the program below writes a
      *> WRITE statement with the INVALID KEY phrase without its scope
      *> terminator as imperative-statement-1 of an inline PERFORM
      *> (§1985:VI.6.21.2), where only imperative statements may stand;
      *> that is the program's only fault. WiseOwl refuses line 26 at
      *> 85 with COBOL2796; a compiler that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X12.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85X12X"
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
               WRITE XREC INVALID KEY DISPLAY "W"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x13
      *> rules: [1985-GR-IV.6.4.2.1.1-3, 1985-GR-IV.6.4.2.1.1.1-2]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR3 (1985-GR-IV.6.4.2.1.1-3) and
      *> §1985:IV.6.4.2.1.1.1 GR2 (1985-GR-IV.6.4.2.1.1.1-2). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a WRITE statement with the NOT INVALID KEY phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 26 of the program below writes a
      *> WRITE statement with the NOT INVALID KEY phrase without its
      *> scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 26 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X13.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85X13X"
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
               WRITE XREC NOT INVALID KEY DISPLAY "W"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x14
      *> rules: [1985-GR-IV.6.4.2.1.1-3, 1985-GR-IV.6.4.2.1.1.1-3]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR3 (1985-GR-IV.6.4.2.1.1-3) and
      *> §1985:IV.6.4.2.1.1.1 GR3 (1985-GR-IV.6.4.2.1.1.1-3). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a WRITE statement with the END-OF-PAGE phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 22 of the program below writes a
      *> WRITE statement with the END-OF-PAGE phrase without its scope
      *> terminator as imperative-statement-1 of an inline PERFORM
      *> (§1985:VI.6.21.2), where only imperative statements may stand;
      *> that is the program's only fault. WiseOwl refuses line 22 at
      *> 85 with COBOL2796; a compiler that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "G85X14P".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF LABEL RECORDS ARE OMITTED
           LINAGE IS 5 LINES WITH FOOTING AT 3.
       01  PREC PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON PRTF.
       D-PARA.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               WRITE PREC AT END-OF-PAGE DISPLAY "W"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x15
      *> rules: [1985-GR-IV.6.4.2.1.1-3, 1985-GR-IV.6.4.2.1.1.1-3]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR3 (1985-GR-IV.6.4.2.1.1-3) and
      *> §1985:IV.6.4.2.1.1.1 GR3 (1985-GR-IV.6.4.2.1.1.1-3). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a WRITE statement with the NOT END-OF-PAGE phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 22 of the program below writes a
      *> WRITE statement with the NOT END-OF-PAGE phrase without its
      *> scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 22 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X15.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "G85X15P".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF LABEL RECORDS ARE OMITTED
           LINAGE IS 5 LINES WITH FOOTING AT 3.
       01  PREC PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON PRTF.
       D-PARA.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               WRITE PREC NOT AT END-OF-PAGE DISPLAY "W"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x38
      *> rules: [1985-GR-IV.6.4.2.1.1-3, 1985-GR-IV.6.4.2.1.1.1-3]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1 GR3 (1985-GR-IV.6.4.2.1.1-3) and
      *> §1985:IV.6.4.2.1.1.1 GR3 (1985-GR-IV.6.4.2.1.1.1-3). An output
      *> test, the accepted half: a WRITE with each of INVALID KEY, NOT
      *> INVALID KEY, END-OF-PAGE and NOT END-OF-PAGE, delimited by
      *> END-WRITE, stands as imperative-statement-1 of an inline
      *> PERFORM. Derived: the second WRITE of key K001 is a duplicate
      *> (INVALID KEY). PRTF's LINAGE-COUNTER is 1 after OPEN OUTPUT
      *> and each WRITE without ADVANCING adds 1 (§1985:VII.3.7.4 GR9d,
      *> c3): 2 is before the footing at 3 (NOT END-OF-PAGE), 3 reaches
      *> it (END-OF-PAGE, §1985:VII.4.7.4 GR18). The declarative USE
      *> AFTER STANDARD ERROR procedure makes the phrase-less and
      *> NOT-only statements legal (§1985:VII.4.4.3 SR2 and its
      *> siblings require AT END or INVALID KEY otherwise); no
      *> exception occurs, so DECLARATIVE is never displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X38.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85X38X"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XKEY.
           SELECT PRTF ASSIGN TO "G85X38P".
       DATA DIVISION.
       FILE SECTION.
       FD  XF LABEL RECORDS ARE STANDARD.
       01  XREC.
           05  XKEY PIC X(4).
           05  XDAT PIC X(4).
       FD  PRTF LABEL RECORDS ARE OMITTED
           LINAGE IS 5 LINES WITH FOOTING AT 3.
       01  PREC PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON XF PRTF.
       D-PARA.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P0.
           OPEN OUTPUT XF PRTF.
           MOVE "K001" TO XKEY.
           MOVE "D001" TO XDAT.
           PERFORM
               WRITE XREC NOT INVALID KEY DISPLAY "NOT INVALID KEY"
               END-WRITE
               WRITE XREC INVALID KEY DISPLAY "INVALID KEY"
               END-WRITE
               MOVE "LINE 1" TO PREC
               WRITE PREC
                   NOT AT END-OF-PAGE DISPLAY "NOT END-OF-PAGE"
               END-WRITE
               MOVE "LINE 2" TO PREC
               WRITE PREC AT END-OF-PAGE DISPLAY "END-OF-PAGE"
               END-WRITE
           END-PERFORM.
           CLOSE XF PRTF.
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM G85X38.
      *>--- test
      *> id: 1985-GR-IV_6_4_2_1_1-4
      *> rules: [1985-GR-IV.6.4.2.1.1-4]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1 GR4 (Conditional Statements and Sentences).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDDEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO DISK
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO REL-KEY.
           MOVE "RECORD-ONE" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAILED"
           END-WRITE.
           CLOSE REL-FILE.
           OPEN I-O REL-FILE.
           MOVE 5 TO REL-KEY.
           DELETE REL-FILE
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "VALID"
           END-DELETE.
           MOVE 1 TO REL-KEY.
           DELETE REL-FILE
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "VALID"
           END-DELETE.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM CONDDEL.
      *>--- test
      *> id: g85_x16
      *> rules: [1985-GR-IV.6.4.2.1.1-4, 1985-GR-IV.6.4.2.1.1.1-2]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR4 (1985-GR-IV.6.4.2.1.1-4) and
      *> §1985:IV.6.4.2.1.1.1 GR2 (1985-GR-IV.6.4.2.1.1.1-2). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a DELETE statement with the INVALID KEY phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 26 of the program below writes a
      *> DELETE statement with the INVALID KEY phrase without its scope
      *> terminator as imperative-statement-1 of an inline PERFORM
      *> (§1985:VI.6.21.2), where only imperative statements may stand;
      *> that is the program's only fault. WiseOwl refuses line 26 at
      *> 85 with COBOL2796; a compiler that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X16.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85X16X"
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
               DELETE XF INVALID KEY DISPLAY "K"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x17
      *> rules: [1985-GR-IV.6.4.2.1.1-4, 1985-GR-IV.6.4.2.1.1.1-2]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR4 (1985-GR-IV.6.4.2.1.1-4) and
      *> §1985:IV.6.4.2.1.1.1 GR2 (1985-GR-IV.6.4.2.1.1.1-2). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a DELETE statement with the NOT INVALID KEY phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 26 of the program below writes a
      *> DELETE statement with the NOT INVALID KEY phrase without its
      *> scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 26 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X17.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85X17X"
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
               DELETE XF NOT INVALID KEY DISPLAY "K"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x18
      *> rules: [1985-GR-IV.6.4.2.1.1-4, 1985-GR-IV.6.4.2.1.1.1-2]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR4 (1985-GR-IV.6.4.2.1.1-4) and
      *> §1985:IV.6.4.2.1.1.1 GR2 (1985-GR-IV.6.4.2.1.1.1-2). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a REWRITE statement with the INVALID KEY phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 26 of the program below writes a
      *> REWRITE statement with the INVALID KEY phrase without its
      *> scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 26 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X18.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85X18X"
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
               REWRITE XREC INVALID KEY DISPLAY "K"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x19
      *> rules: [1985-GR-IV.6.4.2.1.1-4, 1985-GR-IV.6.4.2.1.1.1-2]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR4 (1985-GR-IV.6.4.2.1.1-4) and
      *> §1985:IV.6.4.2.1.1.1 GR2 (1985-GR-IV.6.4.2.1.1.1-2). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a REWRITE statement with the NOT INVALID KEY phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 26 of the program below writes a
      *> REWRITE statement with the NOT INVALID KEY phrase without its
      *> scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 26 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X19.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85X19X"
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
               REWRITE XREC NOT INVALID KEY DISPLAY "K"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x20
      *> rules: [1985-GR-IV.6.4.2.1.1-4, 1985-GR-IV.6.4.2.1.1.1-2]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR4 (1985-GR-IV.6.4.2.1.1-4) and
      *> §1985:IV.6.4.2.1.1.1 GR2 (1985-GR-IV.6.4.2.1.1.1-2). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a START statement with the INVALID KEY phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 26 of the program below writes a
      *> START statement with the INVALID KEY phrase without its scope
      *> terminator as imperative-statement-1 of an inline PERFORM
      *> (§1985:VI.6.21.2), where only imperative statements may stand;
      *> that is the program's only fault. WiseOwl refuses line 26 at
      *> 85 with COBOL2796; a compiler that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X20.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85X20X"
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
               START XF INVALID KEY DISPLAY "K"
           END-PERFORM.
           STOP RUN.
