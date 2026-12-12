*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1563-line-sequential-dynamic-members-below-2023
*> rules: [GR-12.4.5.10.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1563 - a LINE SEQUENTIAL record holding dynamic-length members is read back by the take
      *> step (determination D-FRA (x), docs/CONFORMANCE.md section 3), but the LINE SEQUENTIAL phrase is a
      *> COBOL-2023 introduction (12.4.5.10.3 GR2; the same refusal as pb688-line-sequential-below-2023)
      *> and the DYNAMIC LENGTH clause a COBOL-2014 one (8.5.1.10 / 13.18.19), so below 2023 the program
      *> is refused by the edition gate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1563NEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1563neg.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 A PIC X DYNAMIC LENGTH LIMIT 5.
          05 K PIC X(3).
          05 C PIC X DYNAMIC LENGTH LIMIT 5.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "AA" TO A MOVE "KEY" TO K MOVE "CCCC" TO C
           WRITE R
           CLOSE F
           STOP RUN.
*>--- test
*> id: pb688-line-sequential-fd-site-below-2023
*> rules: [GR-12.4.5.10.3-2]
*> portable: unverified
*>---
      *> The SECOND grammar site of the SAME clause.  WiseOwl COBOL's grammar admits organizationClause from the
      *> file description entry as well as from the file control entry (CobolData.g4 fileDescriptionClause),
      *> so the 12.4.5.10.3 GR2 edition gate has TWO parents and one arm has to cover both - the shape this
      *> repo gets wrong most often (a two-arm dispatch with one arm fixed).  The rule is identical: the LINE
      *> SEQUENTIAL phrase is a COBOL-2023 introduction (the Foreword's main-changes list over ISO/IEC
      *> 1989:2014), so below 2023 it is COBOL0900 wherever it is written.  kb/Work PB688.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb688n2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F
           ORGANIZATION IS LINE SEQUENTIAL.
       01  F-REC PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           CLOSE F
           STOP RUN.
*>--- test
*> id: pb706_organization_record_sequential
*> rules: [GR-12.4.5.10.3-3, GR-12.4.5.10.3-6, FMT-12.4.5.10.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ORGANIZATION IS RECORD SEQUENTIAL (kb/Work PB706).
      *> ISO 12.4.5.10.2 prints the ORGANIZATION clause as
      *>     [ ORGANIZATION IS ] { { LINE | RECORD } SEQUENTIAL
      *>                         | RELATIVE | INDEXED }
      *> and the rendered page (PDF p357) underlines LINE and SEQUENTIAL
      *> but NOT RECORD: an optional word (5.2.3), so RECORD SEQUENTIAL
      *> and a bare SEQUENTIAL are the same alternative.  12.4.5.10.3 GR3:
      *> "The RECORD SEQUENTIAL phrase specifies that the file
      *> organization is record sequential."  GR6: "When the ORGANIZATION
      *> clause is not specified, sequential organization with the RECORD
      *> SEQUENTIAL phrase is implied."  The phrase was a raw parse error
      *> (no grammar alternative) at every edition.
      *>
      *> Three files, one per spelling - RECORD SEQUENTIAL written out,
      *> bare SEQUENTIAL (ORGANIZATION IS omitted too), and no clause -
      *> each written two records and read back.  All three are the same
      *> organization, so every leg reads back exactly what it wrote:
      *>   R: AAAA / BBBB   S: CCCC / DDDD   T: EEEE / FFFF
      *> A leg that mis-bound RECORD SEQUENTIAL to another organization
      *> (or dropped the SELECT) would fail the READ or print nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB706ORS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "pb706r.dat"
               ORGANIZATION IS RECORD SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
           SELECT FS ASSIGN TO "pb706s.dat" SEQUENTIAL.
           SELECT FT ASSIGN TO "pb706t.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  FR.
       01  RR PIC X(4).
       FD  FS.
       01  RS PIC X(4).
       FD  FT.
       01  RT PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FR FS FT.
           WRITE RR FROM "AAAA".
           WRITE RR FROM "BBBB".
           WRITE RS FROM "CCCC".
           WRITE RS FROM "DDDD".
           WRITE RT FROM "EEEE".
           WRITE RT FROM "FFFF".
           CLOSE FR FS FT.
           OPEN INPUT FR FS FT.
           READ FR AT END DISPLAY "R EOF" END-READ.
           DISPLAY "R: " RR.
           READ FR AT END DISPLAY "R EOF" END-READ.
           DISPLAY "R: " RR.
           READ FS AT END DISPLAY "S EOF" END-READ.
           DISPLAY "S: " RS.
           READ FS AT END DISPLAY "S EOF" END-READ.
           DISPLAY "S: " RS.
           READ FT AT END DISPLAY "T EOF" END-READ.
           DISPLAY "T: " RT.
           READ FT AT END DISPLAY "T EOF" END-READ.
           DISPLAY "T: " RT.
           CLOSE FR FS FT.
           GOBACK.
END PROGRAM PB706ORS.
