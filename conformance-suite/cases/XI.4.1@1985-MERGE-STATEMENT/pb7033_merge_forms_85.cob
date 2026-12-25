      *>--- conformance-case
      *> id: pb7033_merge_forms_85
      *> rules: [1985-SR-XI.4.1.3-1, 1985-SR-XI.4.1.3-2,
      *>     1985-SR-XI.4.1.3-5, 1985-SR-XI.4.1.3-6, 1985-SR-XI.4.1.3-7,
      *>     1985-SR-XI.4.1.3-8, 1985-SR-XI.4.1.3-9, 1985-SR-XI.4.1.3-10,
      *>     1985-GR-IX.4.4.4-3, 1985-FMT-XI.4.1.2, 1985-GR-XI.4.1.4-11,
      *>    1985-SR-B.2.1-97]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.3 SR1: the four MERGE statements stand in the
      *> procedure of an ordinary section, not in the declaratives. SR2:
      *> MRG-FILE is described by SD. SR5: the USING and GIVING files
      *> F1, F2, D1, D2, G1, G2, E1, E2 and IDX-FILE are described by
      *> FD. SR6: no two files of one statement are on one reel (each
      *> names its own file). SR7: no file-name is repeated within a
      *> statement. SR8: no pair of the files of a statement is named in
      *> a SAME AREA, SAME SORT AREA or SAME SORT-MERGE AREA clause, and
      *> "The only file-names in a MERGE statement that can be specified
      *> in the same SAME RECORD AREA clause are those associated with
      *> the GIVING phrase": G1 and G2 are the only files in the SAME
      *> RECORD AREA clause. SR9: THRU (first statement) and THROUGH
      *> (third) are equivalent. SR10: IDX-FILE is indexed, the first
      *> data-name of the fourth statement, MK, is under ASCENDING, and
      *> it occupies positions 1 to 2 of its record as IDX-KEY does.
      *> The input files are ordered as the KEY phrase says
      *> (§1985:XI.4.1.4 GR6); the order expected follows GR3
      *> (ascending lowest first, descending highest first) and, for the
      *> equal keys 03, GR4a: the records follow "the order of the
      *> associated input files as specified in the MERGE statement",
      *> F1 before F2 and D1 before D2. ON, KEY, COLLATING and IS are
      *> optional words written in some statements and omitted in
      *> others. The program fixes its collating sequence, ISO-SEQ
      *> (STANDARD-1), so the nonnumeric keys compare in a sequence the
      *> program names.
      *> The legs fail if a form is refused, the merged order differs
      *> from the one derived, a GIVING file lacks a record, or the
      *> indexed output does not hold the four records in key order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-MG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MRG-FILE ASSIGN TO "PB7033MW".
           SELECT F1 ASSIGN TO "PB7033M1".
           SELECT F2 ASSIGN TO "PB7033M2".
           SELECT D1 ASSIGN TO "PB7033M3".
           SELECT D2 ASSIGN TO "PB7033M4".
           SELECT G1 ASSIGN TO "PB7033M5".
           SELECT G2 ASSIGN TO "PB7033M6".
           SELECT E1 ASSIGN TO "PB7033M7".
           SELECT E2 ASSIGN TO "PB7033M8".
           SELECT IDX-FILE ASSIGN TO "PB7033M9"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IDX-KEY.
       I-O-CONTROL.
           SAME RECORD AREA FOR G1 G2.
       DATA DIVISION.
       FILE SECTION.
       SD  MRG-FILE.
       01  MRG-REC.
           05  MK PIC X(2).
           05  MT PIC X(3).
       FD  F1.
       01  F1-REC PIC X(5).
       FD  F2.
       01  F2-REC PIC X(5).
       FD  D1.
       01  D1-REC PIC X(5).
       FD  D2.
       01  D2-REC PIC X(5).
       FD  G1.
       01  G1-REC PIC X(5).
       FD  G2.
       01  G2-REC PIC X(5).
       FD  E1.
       01  E1-REC PIC X(5).
       FD  E2.
       01  E2-REC PIC X(5).
       FD  IDX-FILE.
       01  IDX-REC.
           05  IDX-KEY PIC X(2).
           05  IDX-TAG PIC X(3).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           PERFORM MAKE-INPUTS.
           MERGE MRG-FILE ON ASCENDING KEY MK
               COLLATING SEQUENCE IS ISO-SEQ
               USING F1 F2
               OUTPUT PROCEDURE IS SHOW-1 THRU SHOW-1-END.
           MERGE MRG-FILE ON ASCENDING MK
               USING F1 F2 GIVING G1 G2.
           PERFORM SHOW-GIVING.
           MERGE MRG-FILE DESCENDING KEY MK
               SEQUENCE ISO-SEQ
               USING D1 D2
               OUTPUT PROCEDURE SHOW-3 THROUGH SHOW-3-END.
           MERGE MRG-FILE ASCENDING MK USING E1 E2 GIVING IDX-FILE.
           PERFORM SHOW-INDEXED.
           STOP RUN.
       MAKE-SEC SECTION.
       MAKE-INPUTS.
           OPEN OUTPUT F1 F2 D1 D2 E1 E2.
           MOVE "01F1A" TO F1-REC.
           WRITE F1-REC.
           MOVE "03F1B" TO F1-REC.
           WRITE F1-REC.
           MOVE "05F1C" TO F1-REC.
           WRITE F1-REC.
           MOVE "02F2A" TO F2-REC.
           WRITE F2-REC.
           MOVE "03F2B" TO F2-REC.
           WRITE F2-REC.
           MOVE "06F2C" TO F2-REC.
           WRITE F2-REC.
           MOVE "05D1A" TO D1-REC.
           WRITE D1-REC.
           MOVE "03D1B" TO D1-REC.
           WRITE D1-REC.
           MOVE "01D1C" TO D1-REC.
           WRITE D1-REC.
           MOVE "06D2A" TO D2-REC.
           WRITE D2-REC.
           MOVE "03D2B" TO D2-REC.
           WRITE D2-REC.
           MOVE "02D2C" TO D2-REC.
           WRITE D2-REC.
           MOVE "11E1A" TO E1-REC.
           WRITE E1-REC.
           MOVE "13E1B" TO E1-REC.
           WRITE E1-REC.
           MOVE "12E2A" TO E2-REC.
           WRITE E2-REC.
           MOVE "14E2B" TO E2-REC.
           WRITE E2-REC.
           CLOSE F1 F2 D1 D2 E1 E2.
       SHOW-GIVING-SEC SECTION.
       SHOW-GIVING.
           OPEN INPUT G1.
           MOVE "N" TO EOF-FLAG.
           PERFORM UNTIL EOF-FLAG = "Y"
               READ G1 AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "G1 " G1-REC
               END-READ
           END-PERFORM.
           CLOSE G1.
           OPEN INPUT G2.
           MOVE "N" TO EOF-FLAG.
           PERFORM UNTIL EOF-FLAG = "Y"
               READ G2 AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "G2 " G2-REC
               END-READ
           END-PERFORM.
           CLOSE G2.
       SHOW-INDEXED-SEC SECTION.
       SHOW-INDEXED.
           OPEN INPUT IDX-FILE.
           MOVE "N" TO EOF-FLAG.
           PERFORM UNTIL EOF-FLAG = "Y"
               READ IDX-FILE NEXT AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "IX " IDX-REC
               END-READ
           END-PERFORM.
           CLOSE IDX-FILE.
       OUT1-SEC SECTION.
       SHOW-1.
           MOVE "N" TO EOF-FLAG.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN MRG-FILE AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "M1 " MRG-REC
               END-RETURN
           END-PERFORM.
       SHOW-1-END.
           EXIT.
       OUT3-SEC SECTION.
       SHOW-3.
           MOVE "N" TO EOF-FLAG.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN MRG-FILE AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "M3 " MRG-REC
               END-RETURN
           END-PERFORM.
       SHOW-3-END.
           EXIT.
