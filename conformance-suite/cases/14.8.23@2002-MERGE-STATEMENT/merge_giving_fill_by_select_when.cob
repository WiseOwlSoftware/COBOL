      *>--- conformance-case
      *> id: merge_giving_fill_by_select_when
      *> rules: [2002-GR-14.8.23.3-13, 2014-GR-14.9.23.3-13,
      *>    GR-14.9.24.4-13]
      *> accept: {from: 2002}
      *> requires: [A.3-27, A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:14.8.23.3 GR13 b) (§2014:14.9.23.3 GR13,
      *> §2023:14.9.24.4 GR13): "If there are multiple record
      *> description entries associated with the file referenced by
      *> file-name-4 and the descriptions include a SELECT WHEN
      *> clause, the rules of the SELECT WHEN clause are applied to
      *> the record to select its description. When the record is
      *> described as a national data item [...] the record is filled
      *> with national space characters." c) "Otherwise, the record
      *> is filled with alphanumeric space characters."
      *> The records of FS have two national characters, those of FG
      *> four. The record that starts with N"G" selects the
      *> alphanumeric group FG-A, so it is filled as the group move
      *> of AS2 to AS4 fills AS4. The other record selects FG-N, a
      *> national item, and is filled with national spaces. Fails if
      *> one fill is used for both records.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGSELW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NSEQ.
       SPECIAL-NAMES.
           ALPHABET AL IS NATIVE
           ALPHABET NSEQ FOR NATIONAL IS UCS-4.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgselw1.dat".
           SELECT F2 ASSIGN TO "mrgselw2.dat".
           SELECT FG ASSIGN TO "mrgselwg.dat".
           SELECT FS ASSIGN TO "mrgselws.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC N(2).
       FD F2.
       01 F2-R PIC N(2).
       FD FG CODE-SET IS AL.
       01 FG-A SELECT WHEN IS-GROUP.
          02 FG-K PIC N.
             88 IS-GROUP VALUE N"G".
          02 FILLER PIC N(3).
       01 FG-N PIC N(4) SELECT WHEN OTHER.
       SD FS.
       01 FS-R PIC N(2).
       WORKING-STORAGE SECTION.
       01 AS2.
          02 FILLER PIC N(2) VALUE N"G1".
       01 AS4.
          02 FILLER PIC N(4).
       01 AT-END PIC X VALUE "N".
       01 GROUP-FILL PIC X(12) VALUE "NO RECORD".
       01 ITEM-FILL PIC X(12) VALUE "NO RECORD".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE AS2 TO AS4
           OPEN OUTPUT F1 F2
           MOVE N"G1" TO F1-R
           WRITE F1-R
           MOVE N"N2" TO F2-R
           WRITE F2-R
           CLOSE F1 F2
           MERGE FS ON ASCENDING KEY FS-R USING F1 F2 GIVING FG
           OPEN INPUT FG
           PERFORM UNTIL AT-END = "Y"
               READ FG
                   AT END MOVE "Y" TO AT-END
                   NOT AT END PERFORM LOOK
               END-READ
           END-PERFORM
           CLOSE FG
           DISPLAY "GROUP: " GROUP-FILL
           DISPLAY "NATIONAL ITEM: " ITEM-FILL
           STOP RUN.
       LOOK.
           IF FG-K = N"G"
               IF FG-A = AS4
                   MOVE "ALPHANUMERIC" TO GROUP-FILL
               ELSE
                   MOVE "WRONG" TO GROUP-FILL
               END-IF
           ELSE
               IF FG-N (1:1) = N"N" AND FG-N (2:1) = N"2"
                  AND FG-N (3:1) = N" " AND FG-N (4:1) = N" "
                   MOVE "NATIONAL" TO ITEM-FILL
               ELSE
                   MOVE "WRONG" TO ITEM-FILL
               END-IF
           END-IF.
