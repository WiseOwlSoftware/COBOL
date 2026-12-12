      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f17_01
      *> rules: [1985-FMT-VII.2.5.2]
      *> accept: [85]
      *>---
      *> §1985:VII.2.5.2 - FILE STATUS IS data-name-1, in which only
      *> STATUS is a key word: FILE and IS are optional. Four files use
      *> the four spellings (FILE STATUS IS, STATUS, FILE STATUS, STATUS
      *> IS). Each status item is set to XX before each statement, so
      *> each 00 or 10 shows the clause took effect (§1985:VII.2.5.4 GR1;
      *> 00 and 10 from §1985:VII.1.3.5). A spelling the compiler refuses
      *> fails the translation; one it ignores leaves XX in its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1701.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "G85F17A.DAT"
               FILE STATUS IS ST-A.
           SELECT FB ASSIGN TO "G85F17B.DAT"
               STATUS ST-B.
           SELECT FC ASSIGN TO "G85F17C.DAT"
               FILE STATUS ST-C.
           SELECT FD-FILE ASSIGN TO "G85F17D.DAT"
               STATUS IS ST-D.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  FA-REC PIC X(4).
       FD  FB.
       01  FB-REC PIC X(4).
       FD  FC.
       01  FC-REC PIC X(4).
       FD  FD-FILE.
       01  FD-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-A PIC XX.
       01  ST-B PIC XX.
       01  ST-C PIC XX.
       01  ST-D PIC XX.
       01  R1 PIC XX.
       01  R2 PIC XX.
       01  R3 PIC XX.
       01  R4 PIC XX.
       PROCEDURE DIVISION.
       P1.
           MOVE "XX" TO ST-A.
           OPEN OUTPUT FA.
           MOVE ST-A TO R1.
           MOVE "AAAA" TO FA-REC.
           WRITE FA-REC.
           CLOSE FA.
           MOVE "XX" TO ST-A.
           OPEN INPUT FA.
           MOVE ST-A TO R2.
           MOVE "XX" TO ST-A.
           READ FA AT END MOVE "EOF!" TO FA-REC.
           MOVE ST-A TO R3.
           DISPLAY "A RECORD " FA-REC.
           MOVE "XX" TO ST-A.
           READ FA AT END MOVE "EOF!" TO FA-REC.
           MOVE ST-A TO R4.
           CLOSE FA.
           DISPLAY "A " R1 " " R2 " " R3 " " R4.
           MOVE "XX" TO ST-B.
           OPEN OUTPUT FB.
           MOVE ST-B TO R1.
           MOVE "BBBB" TO FB-REC.
           WRITE FB-REC.
           CLOSE FB.
           MOVE "XX" TO ST-B.
           OPEN INPUT FB.
           MOVE ST-B TO R2.
           MOVE "XX" TO ST-B.
           READ FB AT END MOVE "EOF!" TO FB-REC.
           MOVE ST-B TO R3.
           MOVE "XX" TO ST-B.
           READ FB AT END MOVE "EOF!" TO FB-REC.
           MOVE ST-B TO R4.
           CLOSE FB.
           DISPLAY "B " R1 " " R2 " " R3 " " R4.
           MOVE "XX" TO ST-C.
           OPEN OUTPUT FC.
           MOVE ST-C TO R1.
           MOVE "CCCC" TO FC-REC.
           WRITE FC-REC.
           CLOSE FC.
           MOVE "XX" TO ST-C.
           OPEN INPUT FC.
           MOVE ST-C TO R2.
           MOVE "XX" TO ST-C.
           READ FC AT END MOVE "EOF!" TO FC-REC.
           MOVE ST-C TO R3.
           MOVE "XX" TO ST-C.
           READ FC AT END MOVE "EOF!" TO FC-REC.
           MOVE ST-C TO R4.
           CLOSE FC.
           DISPLAY "C " R1 " " R2 " " R3 " " R4.
           MOVE "XX" TO ST-D.
           OPEN OUTPUT FD-FILE.
           MOVE ST-D TO R1.
           MOVE "DDDD" TO FD-REC.
           WRITE FD-REC.
           CLOSE FD-FILE.
           MOVE "XX" TO ST-D.
           OPEN INPUT FD-FILE.
           MOVE ST-D TO R2.
           MOVE "XX" TO ST-D.
           READ FD-FILE AT END MOVE "EOF!" TO FD-REC.
           MOVE ST-D TO R3.
           MOVE "XX" TO ST-D.
           READ FD-FILE AT END MOVE "EOF!" TO FD-REC.
           MOVE ST-D TO R4.
           CLOSE FD-FILE.
           DISPLAY "D " R1 " " R2 " " R3 " " R4.
           EXIT PROGRAM.
       END PROGRAM G85F1701.
      *>--- test
      *> id: g85_bf20_01
      *> rules: [1985-GR-VII.2.5.4-1, 1985-GR-VII.2.5.4-2]
      *> accept: [85]
      *>---
      *> §1985:VII.2.5.4 GR1 - "the data item referenced by data-name-1
      *> is always updated to contain the value of the I-O status
      *> whenever the I-O status is updated": before every OPEN, WRITE,
      *> READ and CLOSE the program moves "ZZ" into the item of the file
      *> the statement names, so a statement that leaves the item stale
      *> shows ZZ instead of 00 or 10.
      *> §1985:VII.2.5.4 GR2 - the item updated "is the one specified in
      *> the file control entry associated with that statement": FA and
      *> FB each have their own item, and the item of the file a
      *> statement does NOT name holds a sentinel (AA or BB) that must
      *> survive; a statement that stores into the wrong item fails.
      *> §1985:VII.1.3.5 - status 00 for a successful statement, 10 for
      *> a sequential READ with no next logical record, set "prior to
      *> the execution of any imperative statement associated with that
      *> input-output statement": the AT END line shows 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2001.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "g85bf20a.dat"
               FILE STATUS IS FS-A.
           SELECT FB ASSIGN TO "g85bf20b.dat"
               FILE STATUS IS FS-B.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  RA PIC XX.
       FD  FB.
       01  RB PIC XX.
       WORKING-STORAGE SECTION.
       01  FS-A PIC XX VALUE "AA".
       01  FS-B PIC XX VALUE "BB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ZZ" TO FS-A.
           OPEN OUTPUT FA.
           DISPLAY "OPEN-A " FS-A " " FS-B.
           MOVE "ZZ" TO FS-A.
           MOVE "A1" TO RA.
           WRITE RA.
           DISPLAY "WRITE-A " FS-A " " FS-B.
           MOVE "AA" TO FS-A.
           MOVE "ZZ" TO FS-B.
           OPEN OUTPUT FB.
           DISPLAY "OPEN-B " FS-A " " FS-B.
           MOVE "ZZ" TO FS-B.
           MOVE "B1" TO RB.
           WRITE RB.
           DISPLAY "WRITE-B " FS-A " " FS-B.
           MOVE "ZZ" TO FS-A.
           MOVE "BB" TO FS-B.
           CLOSE FA.
           DISPLAY "CLOSE-A " FS-A " " FS-B.
           MOVE "AA" TO FS-A.
           MOVE "ZZ" TO FS-B.
           CLOSE FB.
           DISPLAY "CLOSE-B " FS-A " " FS-B.
           MOVE "ZZ" TO FS-A.
           MOVE "BB" TO FS-B.
           OPEN INPUT FA.
           DISPLAY "OPEN-IN-A " FS-A " " FS-B.
           MOVE "ZZ" TO FS-A.
           MOVE SPACES TO RA.
           READ FA AT END DISPLAY "FIRST READ AT END " FS-A.
           DISPLAY "READ-A " FS-A " " FS-B " " RA.
           MOVE "ZZ" TO FS-A.
           READ FA AT END DISPLAY "AT END " FS-A.
           DISPLAY "READ-A-END " FS-A " " FS-B.
           MOVE "ZZ" TO FS-A.
           CLOSE FA.
           DISPLAY "CLOSE-A " FS-A " " FS-B.
           EXIT PROGRAM.
       END PROGRAM G85BF2001.
      *>--- test
      *> id: 1985-SR-VII_2_5_3-1
      *> rules: [1985-SR-VII.2.5.3-1]
      *> accept: [85]
      *>---
      *> §1985:VII.2.5.3 SR1 (THE FILE STATUS CLAUSE). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO OUTFILE
               FILE STATUS IS FS-CODE OF GRP-A.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE
           LABEL RECORDS ARE STANDARD.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  GRP-A.
           05  FS-CODE PIC XX VALUE "ZZ".
       01  GRP-B.
           05  FS-CODE PIC XX VALUE "XX".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE.
           MOVE "HELLO" TO OUT-REC.
           WRITE OUT-REC.
           CLOSE OUT-FILE.
           DISPLAY FS-CODE OF GRP-A.
           DISPLAY FS-CODE OF GRP-B.
           EXIT PROGRAM.
       END PROGRAM FSQUAL.
      *>--- test
      *> id: g85_bf10_06
      *> rules: [1985-SR-VII.2.5.3-1]
      *> accept: [85]
      *>---
      *> §1985:VII.2.5.3 SR1 - "Data-name-1 may be qualified." FILE STATUS IS
      *> FS OF ST-A, with a second FS under ST-B that must stay untouched.
      *> The values come from §1985:VII.1.3.5 (I-O Status = 00 successful,
      *> I-O Status = 10 "no next logical record exists in the file").
      *>   OPEN A=00 B=** / WRITE A=00 B=** / READ A=00 B=** / EOF A=10 B=**
      *> A compiler that binds the wrong FS shows the status under B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1006.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "bf1006.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS OF ST-A.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  F1-REC                  PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-A.
           05  FS                  PIC XX VALUE "**".
       01  ST-B.
           05  FS                  PIC XX VALUE "**".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           DISPLAY "OPEN A=" FS OF ST-A " B=" FS OF ST-B.
           MOVE "R001" TO F1-REC.
           WRITE F1-REC.
           DISPLAY "WRITE A=" FS OF ST-A " B=" FS OF ST-B.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "EARLY END".
           DISPLAY "READ A=" FS OF ST-A " B=" FS OF ST-B.
           READ F1 AT END DISPLAY "EOF A=" FS OF ST-A " B=" FS OF ST-B.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM G85BF1006.
      *>--- test
      *> id: g85_y94
      *> rules: [1985-SR-VII.2.5.3-2]
      *> portable: unverified
      *>---
      *> §1985:VII.2.5.3 SR2 (cite.py --check OK): "Data-name-1 must be
      *> defined in the Data Division as a two-character data item of
      *> the category alphanumeric". A refusal: FS-N is a PIC 99 item,
      *> category numeric, so it cannot be the FILE STATUS item (the
      *> line of the SELECT entry that names it). Its only fault.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85Y94.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FSP1.DAT" FILE STATUS IS FS-N.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS-N PIC 99.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb5627-file-status-edited-85
      *> rules: [1985-SR-VII.2.5.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5627. §1985:VII.2.5.3 SR2 (cite.py: OK): "Data-name-1
      *> must be defined in the Data Division as a two-character data
      *> item of the category alphanumeric". PIC X0 is two characters
      *> long but alphanumeric edited, a category of its own, so the
      *> FILE STATUS clause is refused under the 1985 rule, not
      *> §2023:12.4.5.8.3 SR2. It compiled and ran with FS=00 before
      *> kb/Work PB850; GnuCOBOL refuses it too. Fixed form: 85 defines
      *> no free form (kb/Work PB5754).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5627G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb850fsae.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SQ-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQ-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 SQ-STATUS PIC X0.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SQF
           CLOSE SQF
           STOP RUN.
      *>--- test
      *> id: pb5627-file-status-file-section-85
      *> rules: [1985-SR-VII.2.5.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5627. §1985:VII.2.5.3 SR2 (cite.py: OK): data-name-1
      *> "must be defined in the Data Division as a two-character data item
      *> of the category alphanumeric and must not be defined in the File
      *> Section, Report Section, or the Communication Section". FS-ITEM is
      *> a record item of the file's own FD, so it is refused under that
      *> rule. COBOL-85 has no local-storage section, which the 2023
      *> message (§2023:12.4.5.8.3 SR2) names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5627C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb5627c.txt"
               FILE STATUS IS FS-ITEM.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05  FS-ITEM PIC XX.
           05  F-DATA PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb5627-file-status-occurs-85
      *> rules: [1985-SR-VII.2.5.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5627. FILE STATUS IS W-FS where W-FS is a table element
      *> (§1985:VII.2.5.3 SR2 "two-character data item of the category
      *> alphanumeric"): the operand is written without the subscript a
      *> table element reference must carry (§1985:IV.4.3.8.2.3 SR4), and
      *> the clause is no context that writes none. The refusal names the
      *> 1985 rule, not §2023:12.4.5.8.3 SR1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5627B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb5627b.txt"
               FILE STATUS IS W-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  W-T.
           05  W-FS PIC XX OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb5801_file_status_level66_85
      *> rules: [1985-SR-VII.2.5.3-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5801. §1985:VII.2.5.3 SR2: "must be defined in the
      *>   Data Division as a two-character data item of the category
      *>   alphanumeric". FS66 RENAMES the PIC XX item G-FS, and
      *>   §1985:VI.5.11.4 GR2: "all of the data attributes of data-name-2
      *>   become the data attributes for data-name-1", so FS66 is such an
      *>   item in Working-Storage and the clause is legal.
      *> DERIVATION. §1985:VII.2.5.4 GR1: "the data item referenced by
      *>   data-name-1 is always updated to contain the value of the I-O
      *>   status". OPEN OUTPUT succeeds: 00, seen through G-FS, the
      *>   storage FS66 renames. The READ of the one record: 00. The
      *>   second READ finds no next record, the at end condition: 10.
      *> Fails if the compiler ends with an exception (it did, kb/Work
      *>   PB5801), or stores the status anywhere but G-FS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5801FS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO P5801FS
               FILE STATUS IS FS66.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01  G1.
           02  G-FS PIC XX VALUE "ZZ".
       66  FS66 RENAMES G-FS.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           DISPLAY "OPEN " G-FS.
           MOVE "ABCD" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "EOF".
           DISPLAY "READ " FS66 " " R1.
           READ F1 AT END DISPLAY "AT END " FS66.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM PB5801FS.
      *>--- test
      *> id: pb5870_file_status_group_item_85
      *> rules: [1985-SR-VII.2.5.3-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5870, item 1. §1985:VII.2.5.3 SR2: the FILE STATUS
      *> item must be "a two-character data item of the category
      *> alphanumeric"; the 1985 text gives a group item the class
      *> alphanumeric and names no category for it. The determination
      *> D-85-GROUP-CATEGORY (docs/conformance/3/): a group item is of
      *> the category alphanumeric, as GnuCOBOL has it, so FSG, a group
      *> of two PIC 9 items, is a legal FILE STATUS item and the
      *> program compiles: it prints RAN. A compiler that held the
      *> group not alphanumeric would refuse the clause and print
      *> nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5870FSG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5870.dat"
               FILE STATUS IS FSG.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01 FSG.
          02 FSG1 PIC 9.
          02 FSG2 PIC 9.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RAN".
           EXIT PROGRAM.
       END PROGRAM PB5870FSG.
