      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2fsu01_status_updated_per_statement
      *> rules: [2002-GR-12.3.4.7.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.7.3 GR1 - "the data item referenced by data-name-1
      *> is updated to contain the value of the I-O status for the file
      *> connector referenced by the subject of the entry when the I-O
      *> status associated with that file connector is updated as a
      *> result of an input-output statement." NOTE: "In the case where a
      *> file-name is global and data-name-1 is not, data-name-1 is
      *> updated by references to file-name in contained programs".
      *>   cite.py --check "§2002:12.3.4.7.3 GR1" -> OK
      *> The values are the 2002 list (cite.py OK for each clause):
      *>   00 §2002:9.1.12.1 GR1; 10 §2002:9.1.12.3 GR1a;
      *>   38 §2002:9.1.12.5 GR6 "an OPEN statement is attempted on a
      *>   file connector previously closed with lock"; 46 §2002:9.1.12.6
      *>   item 6 b) (the preceding READ was unsuccessful); 42
      *>   §2002:9.1.12.6 GR2 (CLOSE of a connector not open).
      *> EC-I-O checking is not enabled, so no exception links to the
      *> status (§2002:14.5.12.1) and  each statement continues.
      *> DERIVATION OF THE EXPECTED OUTPUT (LFS reset to XX before each
      *> statement whose update is pinned, so a missing update shows XX):
      *>   OPEN OUTPUT GF                        => OPEN OUTPUT 00
      *>   OPEN INPUT, READ ONE                  => READ 1 00 ONE
      *>   contained G2FSU01I READs GF at end; LFS is the outer
      *>   program's local item                  => AFTER INNER 10
      *>   READ after the unsuccessful READ      => READ 3 46
      *>   CLOSE                                 => CLOSE 00
      *>   CLOSE again (not open)                => CLOSE AGAIN 42
      *>   LF: CLOSE WITH LOCK, then OPEN INPUT  => CLOSE LOCK 00 /
      *>                                            REOPEN 38
      *> A leg fails if a status is not stored (XX), if the contained
      *> program's READ does not update the outer local item, or if a
      *> 2023 list is applied (no 38 at 2002 would be 41 or 00).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FSU01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GF ASSIGN TO "G2FSU01G.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS LFS.
           SELECT LF ASSIGN TO "G2FSU01L.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS KFS.
       DATA DIVISION.
       FILE SECTION.
       FD  GF IS GLOBAL.
       01  GR          PIC X(4).
       FD  LF.
       01  LR          PIC X(4).
       WORKING-STORAGE SECTION.
       01  LFS         PIC XX.
       01  KFS         PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "XX" TO LFS.
           OPEN OUTPUT GF.
           DISPLAY "OPEN OUTPUT " LFS.
           MOVE "ONE " TO GR. WRITE GR.
           CLOSE GF.
           OPEN INPUT GF.
           MOVE "XX" TO LFS.
           READ GF AT END CONTINUE END-READ.
           DISPLAY "READ 1 " LFS " " GR.
           MOVE "XX" TO LFS.
           CALL "G2FSU01I".
           DISPLAY "AFTER INNER " LFS.
           MOVE "XX" TO LFS.
           READ GF AT END CONTINUE END-READ.
           DISPLAY "READ 3 " LFS.
           MOVE "XX" TO LFS.
           CLOSE GF.
           DISPLAY "CLOSE " LFS.
           MOVE "XX" TO LFS.
           CLOSE GF.
           DISPLAY "CLOSE AGAIN " LFS.
           OPEN OUTPUT LF.
           MOVE "AAAA" TO LR. WRITE LR.
           MOVE "XX" TO KFS.
           CLOSE LF WITH LOCK.
           DISPLAY "CLOSE LOCK " KFS.
           MOVE "XX" TO KFS.
           OPEN INPUT LF.
           DISPLAY "REOPEN " KFS.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FSU01I.
       PROCEDURE DIVISION.
       MAIN-P.
           READ GF AT END CONTINUE END-READ.
           GOBACK.
       END PROGRAM G2FSU01I.
       END PROGRAM G2FSU01.
      *>--- test
      *> id: g2fsq01_qualified_file_status
      *> rules: [2002-SR-12.3.4.7.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.7.2 SR1 - "Data-name-1 may be qualified."
      *>   cite.py --check "§2002:12.3.4.7.2 SR1" -> OK
      *> The rule GRANTS a form, so this ACCEPTED case writes it twice:
      *> FILE STATUS IS FS OF G2 for F1 and FILE STATUS IS FS OF G1 for
      *> F2, with G1 declared first. Each status must land in the item
      *> its qualifier names and leave the other FS untouched.
      *> §2002:12.3.4.7.3 GR1: "the data item referenced by data-name-1
      *> is updated to contain the value of the I-O status for the file
      *> connector referenced by the subject of the entry"
      *>   -> cite.py OK §2002:12.3.4.7.3 GR1
      *> Derived (G1's FS starts "AA", G2's "BB"; each line can fail):
      *>  O1: OPEN OUTPUT F1 succeeds, "00" (§2002:9.1.12.1) goes to FS
      *>   OF G2 only -> "O1 G1=AA G2=00".
      *>  O2: OPEN INPUT of the OPTIONAL file F2, whose physical file is
      *>   not present: "the file is described as optional and the
      *>   physical file is not present" -> "05" (§2002:9.1.12.1), to FS
      *>   OF G1 only -> "O2 G1=05 G2=00".
      *>  O3: the first READ of F2: "a sequential READ statement is
      *>   attempted for the first time on a file described as optional
      *>   and the physical file is not present" -> "10" (§2002:9.1.12.3)
      *>   -> "O3 G1=10 G2=00".
      *>  O4: FS OF G2 is reset to "BB", then CLOSE F1 succeeds -> "00"
      *>   to FS OF G2; G1 keeps "10" -> "O4 G1=10 G2=00".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FSQ01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2FSQ01.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS OF G2.
           SELECT OPTIONAL F2 ASSIGN TO "G2FSQ01-ABSENT.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS OF G1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 G1.
          05 FS PIC XX VALUE "AA".
       01 G2.
          05 FS PIC XX VALUE "BB".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F1
           DISPLAY "O1 G1=" FS OF G1 " G2=" FS OF G2
           OPEN INPUT F2
           DISPLAY "O2 G1=" FS OF G1 " G2=" FS OF G2
           READ F2 AT END CONTINUE END-READ
           DISPLAY "O3 G1=" FS OF G1 " G2=" FS OF G2
           MOVE "BB" TO FS OF G2
           CLOSE F1
           DISPLAY "O4 G1=" FS OF G1 " G2=" FS OF G2
           CLOSE F2
           GOBACK.
       END PROGRAM G2FSQ01.
      *>--- test
      *> id: g2fst01_status_item_sections
      *> rules: [2002-SR-12.3.4.7.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.7.2 SR2 - "Data-name-1 shall be a two-character
      *> data item of the category alphanumeric, defined in the
      *> working-storage, local-storage, or linkage section."
      *>   cite.py --check "§2002:12.3.4.7.2 SR2" -> OK
      *> One FILE STATUS item from each admitted section: WFS
      *> (working-storage), LFS (local-storage), KFS (linkage, the
      *> caller's WFS2 passed BY REFERENCE). Each file is absent and
      *> not OPTIONAL, so OPEN INPUT gives I-O status 35
      *> (§2002:9.1.12.5 GR4, cite.py OK) and §2002:12.3.4.7.3 GR1
      *> stores it in the entry's item.
      *> DERIVATION: WS=35 / LOCAL=35 / CALLER SEES 35 (the linkage item
      *> is the caller's).
      *> A leg fails if any admitted section's item is refused, or if
      *> the status does not reach the item (WS/LOCAL/CALLER not 35).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FST01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F0 ASSIGN TO "G2FST01W-ABSENT.DAT"
               FILE STATUS IS WFS.
       DATA DIVISION.
       FILE SECTION.
       FD  F0.
       01  R0          PIC X(4).
       WORKING-STORAGE SECTION.
       01  WFS         PIC XX VALUE "??".
       01  WFS2        PIC XX VALUE "??".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT F0.
           DISPLAY "WS=" WFS.
           CALL "G2FST01S" USING WFS2.
           DISPLAY "CALLER SEES " WFS2.
           GOBACK.
       END PROGRAM G2FST01.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FST01S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2FST01L-ABSENT.DAT"
               FILE STATUS IS LFS.
           SELECT F2 ASSIGN TO "G2FST01K-ABSENT.DAT"
               FILE STATUS IS KFS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1          PIC X(4).
       FD  F2.
       01  R2          PIC X(4).
       LOCAL-STORAGE SECTION.
       01  LFS         PIC XX VALUE "??".
       LINKAGE SECTION.
       01  KFS         PIC XX.
       PROCEDURE DIVISION USING KFS.
       MAIN-P.
           OPEN INPUT F1.
           DISPLAY "LOCAL=" LFS.
           OPEN INPUT F2.
           GOBACK.
       END PROGRAM G2FST01S.
      *>--- test
      *> id: g2fst02-status-item-in-cd-record
      *> rules: [2002-SR-12.3.4.7.2-2]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.7.2 SR2 - "Data-name-1 shall be a two-character
      *> data item of the category alphanumeric, defined in the
      *> working-storage, local-storage, or linkage section."
      *>   cite.py --check "§2002:12.3.4.7.2 SR2" -> OK
      *> CFS is a two-character alphanumeric item, but it is in the
      *> record under a CD of the communication section, which the list
      *> does not admit: the FILE STATUS clause shall be refused at its
      *> data-name-1. (The communication section is obsolete at 2002,
      *> COBOL0903, which does not by itself refuse.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FST02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2FST02-ABSENT.DAT"
               FILE STATUS IS CFS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1          PIC X(4).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 CFS      PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT F1.
           DISPLAY "CFS=" CFS.
           STOP RUN.
