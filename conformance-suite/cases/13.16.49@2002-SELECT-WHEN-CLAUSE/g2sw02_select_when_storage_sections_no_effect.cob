      *>--- conformance-case
      *> id: g2sw02_select_when_storage_sections_no_effect
      *> rules: [2002-GR-13.16.49.3-2, 2014-SR-13.18.51.2-1,
      *>    2014-FMT-13.18.51.1, 2002-SR-13.16.49.2-1]
      *> accept: [2002, 2014]
      *> requires: [A.4.8, A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.49.3 GR2 - "SELECT WHEN clauses of record
      *>   description entries specified in the working-storage
      *>   section, local-storage section, or the linkage section have
      *>   no effect" (cite.py --check OK). §2002:13.16.49.2 SR1 lets
      *>   the clause stand at the 01 level of an entry in each of
      *>   those sections (cite.py --check OK).
      *> The storage-section entry can only matter where a description
      *> other than a file-section record is used: a file with NO record
      *> description entries, which §2002:13.3.4.2 SR3b/SR3c write
      *> through the FILE ... FROM and READ ... INTO forms (cite.py
      *> --check OK). (No CODE-SET: the bytes of a coded character set
      *> such as EBCDIC on the medium are the implementor's to show.)
      *> WS-REC (working-storage) and LS-REC (local-storage) each carry a
      *> SELECT WHEN whose condition is FALSE (tag "B", condition-name
      *> "A"). By GR2 that clause has no effect, so it neither selects
      *> nor fails anything:
      *>  W  WRITE FILE F FROM WS-REC: the write succeeds  => "W 00"
      *>     (a clause given file-section effect would select nothing
      *>     and fail the write with status 45, §2002:13.16.49.3 GR4)
      *>  R  READ F INTO LS-REC: the implied alphanumeric record
      *>     (§2002:14.8.29.3 GR5) is moved;
      *>     LS-REC's false clause has no effect      => "R 00 BXYZ"
      *>  K  the linkage record LK-REC of a called program addresses
      *>     WS-REC (BY REFERENCE)                         => "K BXYZ"
      *>  M  MOVE "Q" TO LK-KEY changes the tag; nothing is selected or
      *>     re-described                                  => "M QXYZ"
      *>  A  the caller sees the change through WS-REC     => "A QXYZ"
      *> Why it can fail: a storage-section clause refused, or evaluated
      *> as a file-section clause (W or R with status 45).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SW02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2sw02.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 4 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  WS-REC SELECT WHEN WS-IS-A.
           05 WS-KEY PIC X VALUE "B".
              88 WS-IS-A VALUE "A".
           05 WS-TXT PIC X(3) VALUE "XYZ".
       LOCAL-STORAGE SECTION.
       01  LS-REC SELECT WHEN LS-IS-A.
           05 LS-KEY PIC X.
              88 LS-IS-A VALUE "A".
           05 LS-TXT PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           WRITE FILE F FROM WS-REC
           DISPLAY "W " FS
           CLOSE F
           OPEN INPUT F
           READ F INTO LS-REC END-READ
           DISPLAY "R " FS " " LS-REC
           CLOSE F
           CALL "G2SW02S" USING WS-REC
           DISPLAY "A " WS-REC
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SW02S.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-REC SELECT WHEN LK-IS-A.
           05 LK-KEY PIC X.
              88 LK-IS-A VALUE "A".
           05 LK-TXT PIC X(3).
       PROCEDURE DIVISION USING LK-REC.
       SUB-P.
           DISPLAY "K " LK-REC
           MOVE "Q" TO LK-KEY
           DISPLAY "M " LK-REC
           GOBACK.
       END PROGRAM G2SW02S.
       END PROGRAM G2SW02.
