*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb749_sort_implicit_statement_status
*> rules: [GR-12.4.5.8.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB749 - THE AS-IF READ AND WRITE OF A SORT/MERGE TRANSFER
      *> SET THE I-O STATUS, UPDATE THE FILE STATUS ITEM AND RAISE
      *> EC-I-O-WARNING. 14.9.40.4 GR12 b) obtains each USING record "as
      *> if a READ statement with the NEXT phrase, the IGNORING LOCK
      *> phrase, and the AT END phrase had been executed", and GR15 b)
      *> writes each GIVING record "as if a WRITE statement without any
      *> optional phrases had been executed" (14.9.24.4 GR7 b) and GR12 b)
      *> say the same for MERGE). 9.1.13.1: "The value of the I-O status is
      *> set during the execution of a CLOSE, DELETE, OPEN, READ, REWRITE,
      *> START, UNLOCK or WRITE statement and prior to the execution of
      *> any ... applicable exception processing statements", and "Any I-O
      *> status associated with an unsuccessful completion or a nonzero
      *> successful completion is associated with an exception
      *> condition"; the exception-name for a successful completion whose
      *> status is not 00 is EC-I-O-WARNING. 12.4.5.8.4 GR1 puts the
      *> status in the program's FILE STATUS item. "These implicit
      *> functions are performed such that any applicable USE procedures
      *> are executed" - so with EC-I-O-WARNING turned on (7.3.25.4 GR4) the
      *> declarative below runs DURING the SORT, once for each as-if
      *> statement whose status is nonzero and successful, and sees the
      *> status of THAT statement in the FILE STATUS item:
      *>   A  USING F2, a LINE SEQUENTIAL file whose 7-character line is
      *>      longer than the 5-character record: the first as-if READ is
      *>      successful with status 06 (14.9.30.4 GR15), the second reads
      *>      the 2 characters left, 00.  ONE declarative run, F2=06.
      *>   B  GIVING a sequential file: every as-if WRITE is 00, so the
      *>      declarative (turned on for this statement too) must NOT run,
      *>      and the FILE STATUS item is 00 after every record and after
      *>      the statement.  No DECL line.
      *> After each statement the implicit CLOSE has set both items to 00.
      *> A leg fails if the implicit READ or WRITE neither stores its
      *> status nor offers it to the declarative (no DECL line), or runs
      *> it with a stale status (the OPEN's or the previous statement's).
       >>TURN EC-I-O-WARNING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB749SORT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb749sort.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb749sort.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS FS.
           SELECT GF ASSIGN TO "pb749sortg.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS GS.
           SELECT SRT ASSIGN TO "pb749sort.tmp".
           SELECT SRG ASSIGN TO "pb749sortg.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(7).
       FD F2.
       01 R2 PIC X(5).
       FD GF.
       01 G-REC PIC X(3).
       SD SRT.
       01 SRT-REC PIC X(5).
       SD SRG.
       01 SRG-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX VALUE "??".
       01 GS PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-WARNING.
       H-P.
           DISPLAY "DECL F2=" FS " G=" GS " " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "ABCDEFG" TO R1
           WRITE R1
           CLOSE F1
           SORT SRT ON ASCENDING KEY SRT-REC USING F2
               OUTPUT PROCEDURE SHOW.
           DISPLAY "A AFTER F2=" FS
           SORT SRG ON ASCENDING KEY SRG-REC
               INPUT PROCEDURE FEED
               GIVING GF.
           DISPLAY "B AFTER G=" GS
           GOBACK.
       SHOW SECTION.
       SHOW-P.
           PERFORM 2 TIMES
               RETURN SRT AT END DISPLAY "END" NOT AT END
                   DISPLAY "REC [" SRT-REC "]"
               END-RETURN
           END-PERFORM.
       FEED SECTION.
       FEED-P.
           MOVE "1AA" TO SRG-REC
           RELEASE SRG-REC
           MOVE "2AA" TO SRG-REC
           RELEASE SRG-REC.
END PROGRAM PB749SORT.
*>--- test
*> id: pb1080-file-status-item-shape
*> rules: [SR-12.4.5.8.3-1, SR-12.4.5.8.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1080 — ISO §2023:12.4.5.8.3 SR1 "Data-name-1 shall not be subject to any OCCURS clauses" and SR2
      *> "Data-name-1 shall reference a two-character data item of the category alphanumeric, defined in the
      *> working-storage, local-storage, or linkage section". Each FILE STATUS item below breaks one: a table
      *> element (died at OPEN), PIC 99 (crashed the C# backend), PIC X(3) (a padded status), an FD record
      *> (wrong section). All compiled clean before the screen existed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1080NG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb1080a.dat" FILE STATUS IS FS-T.
           SELECT F2 ASSIGN TO "pb1080b.dat" FILE STATUS IS FS-N.
           SELECT F3 ASSIGN TO "pb1080c.dat" FILE STATUS IS FS-3.
           SELECT F4 ASSIGN TO "pb1080d.dat" FILE STATUS IS R3.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       FD F2.
       01 R2 PIC X(10).
       FD F3.
       01 R3 PIC XX.
       FD F4.
       01 R4 PIC X(10).
       WORKING-STORAGE SECTION.
       01 T.
          05 FS-T PIC XX OCCURS 3.
       01 FS-N PIC 99.
       01 FS-3 PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb850-file-status-alphanumeric-edited
*> rules: [SR-12.4.5.8.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.8.3 SR2: "Data-name-1 shall reference a two-character data item of the
*> category alphanumeric". PIC X0 is two characters long but category ALPHANUMERIC-EDITED (8.5.2.4),
*> a category of its own in 8.5.2.1 Table 2, so SR2 refuses it. It compiled and ran with FS=00
*> before kb/Work PB850; GnuCOBOL refuses it too.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB850FSAE.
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
*> id: pb1080-file-status-dynamic-based
*> rules: [SR-12.4.5.8.3-3, SR-12.4.5.8.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1080 — ISO §2023:12.4.5.8.3 SR3 "Data-name-1 shall not reference a dynamic-length elementary item
      *> or a variable-length group" and SR4 "Data-name-1 shall not be subject to a BASED clause in its data
      *> description". The dynamic-length item ran with a one-character status; the BASED item died
      *> EC-DATA-PTR-NULL at OPEN. (DYNAMIC LENGTH is a COBOL-2014 introduction, so the program exists from 2014.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1080ND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb1080e.dat" FILE STATUS IS FS-D.
           SELECT F2 ASSIGN TO "pb1080f.dat" FILE STATUS IS FS-B.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       FD F2.
       01 R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS-D PIC X DYNAMIC LENGTH.
       01 FS-B PIC XX BASED.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
