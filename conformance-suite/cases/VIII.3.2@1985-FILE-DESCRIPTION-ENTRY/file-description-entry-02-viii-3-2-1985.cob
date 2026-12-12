      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VIII_3_2_4-6
      *> rules: [1985-GR-VIII.3.2.4-6]
      *> accept: [85]
      *>---
      *> §1985:VIII.3.2.4 GR6 (THE FILE DESCRIPTION ENTRY). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELVAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO RELDISK
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           VALUE OF FILE-ID IS "RELDATA".
       01  REL-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE "RECORD-ONE" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           READ REL-FILE AT END DISPLAY "EOF".
           DISPLAY REL-REC.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM RELVAL.
      *>--- test
      *> id: pb5299-value-of-table-element-relative
      *> rules: [1985-GR-VIII.3.2.4-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5299. §1985:VII.3.9.3 SR1: data-name-1 "cannot be
      *> subscripted", and "Each table element reference must be
      *> subscripted except" in a SEARCH subject, a REDEFINES clause or an
      *> OCCURS KEY IS phrase (§1985:IV.4.3.8.2.3 SR4), so a table element
      *> can never be the data-name of a VALUE OF clause. E is one. The
      *> relative FD takes the sequential FD's clause (§1985:VIII.3.2.4
      *> GR6). Refused at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5299REL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFX ASSIGN TO "pb5299r.dat" ORGANIZATION RELATIVE
               ACCESS RANDOM RELATIVE KEY RK FILE STATUS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RFX
           VALUE OF FILE-ID E.
       01  RFX-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       01  FS PIC XX.
       01  T. 05 E PIC X(10) OCCURS 2 TIMES.
       PROCEDURE DIVISION.
       P.  STOP RUN.
      *>--- test
      *> id: 1985-SR-VIII_3_2_3-1
      *> rules: [1985-SR-VIII.3.2.3-1]
      *> portable: unverified
      *>---
      *> §1985:VIII.3.2.3 SR1 (THE FILE DESCRIPTION ENTRY). A refusal:
      *> the rule forbids line 11 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL0001 there; a compiler that accepts
      *> it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELFILE ASSIGN TO DISK1
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       RELFILE.
       01  REL-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: g85_bf22_02
      *> rules: [1985-SR-VIII.3.2.3-2]
      *> accept: [85]
      *>---
      *> §1985:VIII.3.2.3 SR2 - the clauses after file-name-1 in any order
      *> (relative file). RULE (cite.py OK): "The clauses which follow
      *> file-name-1 may appear in any order." The printed order
      *> (§1985:VIII.3.2.2) is BLOCK, RECORD, LABEL, VALUE OF, DATA. REL-F
      *> writes them REVERSED: DATA / LABEL / RECORD / BLOCK. The program
      *> must translate at 85 and the file must work. DERIVATION: two
      *> 4-character records QRST, UVWX written in sequential access,
      *> read back in order, then AT END: R1=QRST R2=UVWX EOF.
      *> A leg fails if the reversed order is refused or the records
      *> differ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2202.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-F ASSIGN TO "G85BF222.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-F
           DATA RECORD IS REL-F-REC
           LABEL RECORDS ARE STANDARD
           RECORD CONTAINS 4 CHARACTERS
           BLOCK CONTAINS 1 RECORDS.
       01  REL-F-REC PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT REL-F.
           MOVE "QRST" TO REL-F-REC.
           WRITE REL-F-REC INVALID KEY DISPLAY "BADW".
           MOVE "UVWX" TO REL-F-REC.
           WRITE REL-F-REC INVALID KEY DISPLAY "BADW".
           CLOSE REL-F.
           OPEN INPUT REL-F.
           READ REL-F AT END DISPLAY "EOF1".
           DISPLAY "R1=" REL-F-REC.
           READ REL-F AT END DISPLAY "EOF2".
           DISPLAY "R2=" REL-F-REC.
           READ REL-F AT END DISPLAY "EOF".
           CLOSE REL-F.
           EXIT PROGRAM.
       END PROGRAM G85BF2202.
      *>--- test
      *> id: 1985-SR-VIII_3_2_3-3
      *> rules: [1985-SR-VIII.3.2.3-3]
      *>---
      *> §1985:VIII.3.2.3 SR3 (THE FILE DESCRIPTION ENTRY, relative
      *> I-O): "One or more record description entries must follow
      *> the file description entry." The relative file's FD below
      *> has a RECORD clause and no record description entry, which
      *> the rule forbids at 85 (the 2002 and later editions permit
      *> it). A refusal: a compiler that accepts the FD fails
      *> (kb/Work PB5071).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5071RL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "N5071RL"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE RECORD CONTAINS 10 CHARACTERS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
