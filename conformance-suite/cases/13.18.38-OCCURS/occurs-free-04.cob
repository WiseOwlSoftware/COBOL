*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1262-constant-record-type-clone-depending
*> rules: [SR-13.18.38.3-19]
*> portable: unverified
*>---
      *> kb/Work PB1262 - SR19 reaches an item a TYPE clause brings into the CONSTANT RECORD (the composed entry, not only the written one).
      *>   cite.py --check 13.18.38.3 "A format 2 OCCURS clause shall not be specified in any data item subordinate to a data item described with the CONSTANT RECORD clause" -> OK
      *> COBOL1549 (constant-record-rule). The positive twin is conformance/2002/pb1262_constant_record_fixed_table.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1262N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 TT TYPEDEF.
          05 T PIC X OCCURS 1 TO 3 DEPENDING ON N.
       01 C CONSTANT RECORD.
          05 X TYPE TT.
       PROCEDURE DIVISION.
           DISPLAY C.
           STOP RUN.
*>--- test
*> id: pb1262-constant-record-occurs-depending
*> rules: [SR-13.18.38.3-19, SR-13.18.38.3-23]
*> portable: unverified
*>---
      *> kb/Work PB1262 - SR19 and SR23 - a format 2 table (OCCURS ... DEPENDING ON) subordinate to a CONSTANT RECORD.
      *>   cite.py --check 13.18.38.3 "A format 2 OCCURS clause shall not be specified in any data item subordinate to a data item described with the CONSTANT RECORD clause" -> OK
      *> COBOL1549 (constant-record-rule). The positive twin is conformance/2002/pb1262_constant_record_fixed_table.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1262N0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 C CONSTANT RECORD.
          05 T PIC X OCCURS 1 TO 3 DEPENDING ON N VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY C.
           STOP RUN.
*>--- test
*> id: pb885-odo-depending-subscripted
*> rules: [SR-13.18.38.3-2]
*> portable: unverified
*>---
      *> AN OCCURS ... DEPENDING ON OPERAND SHALL NOT BE SUBSCRIPTED (kb/Work PB885, the data-division arm).
      *> ISO/IEC 1989:2023 §2023:13.18.38.3 SR2 (all formats): "Data-name-1 and data-name-2 shall not be
      *> subscripted." The capture used to glue the reference into the name WS-TE(2) and report it "not
      *> defined"; it is now the ONE data-name-n screen, which names the subscript (COBOL2024).
      *> COBOL-2002 admits the subscript: data-name-1 "may be qualified" (§2002:13.16.36.2 SR2), and a data-name-n operand
      *> is a "User-defined word, including qualification and subscription if needed" (§2002:5.1.3). This program is
      *> refused at 85, 2014 and 2023; cases/13.16.36@2002-OCCURS-CLAUSE/pb5658_odo_subscripted is the 2002 witness.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB885ODS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-TE PIC 9 OCCURS 3 TIMES.
       01 T1.
          05 E1 PIC X OCCURS 1 TO 5 DEPENDING ON WS-TE (2).
       PROCEDURE DIVISION.
           DISPLAY T1
           STOP RUN.
*>--- test
*> id: pb885-report-depending-subscripted
*> rules: [SR-13.18.38.3-2]
*> portable: unverified
*>---
      *> A REPORT-WRITER OCCURS ... DEPENDING ON OPERAND SHALL NOT BE SUBSCRIPTED (kb/Work PB885).
      *> ISO/IEC 1989:2023 §2023:13.18.38.3 SR2 (all formats): "Data-name-1 and data-name-2 shall not be
      *> subscripted." The grammar's shared dataReference parses WS-TE (2), and the binder used to keep the
      *> name and DROP the subscript in silence — this entry printed three repetitions where WS-TE (2) = 2
      *> asked for two. The capture is now the ONE data-name-n screen (COBOL2024). The report-writer
      *> OCCURS clause is COBOL-2002, so 1985 rejects it earlier, under the edition gate.
      *> COBOL-2002 admits the subscript (§2002:13.16.36.2 SR2, §2002:5.1.3; the witness is
      *> cases/13.16.36@2002-OCCURS-CLAUSE/pb5658_report_odo_subscripted), so this case is refused at 2014 and 2023 only.
      *> At 2002 RPT has no PAGE clause and LINE 1 is absolute: "If the report is not divided into pages, all its LINE
      *> clauses shall be relative" (§2002:13.16.33.2 SR5) refuses it with COBOL2199, a rule this case does not test.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB885RDS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb885rds.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-TE PIC 9 OCCURS 3 TIMES.
       REPORT SECTION.
       RD RPT.
       01 DTL TYPE IS DETAIL.
          02 LINE 1.
             03 COLUMN 1 PIC X OCCURS 1 TO 3 TIMES
                DEPENDING ON WS-TE (2) STEP 2 VALUE "A".
       PROCEDURE DIVISION.
           MOVE 2 TO WS-TE (2)
           OPEN OUTPUT PRTF
           INITIATE RPT
           GENERATE DTL
           TERMINATE RPT
           CLOSE PRTF
           STOP RUN.
*>--- test
*> id: pb1261-depending-in-sibling-fd-record
*> rules: [SR-13.18.38.3-20]
*> portable: unverified
*>---
      *> kb/Work PB1261 - ISO 13.18.38.3 SR20: data-name-1 "shall not occupy a byte position within
      *> the range of the first byte position defined by the data description entry containing the
      *> OCCURS clause and the last byte position defined by the record description entry". ISO
      *> 13.18.33.4 GR3 makes R1 and R2 implicit redefinitions of ONE area, so N (byte 1 of R2) is
      *> T's first byte. The same-record case was already refused; this is the other-record arm.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1261N20.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB1261N20.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R1.
           05 T PIC X OCCURS 1 TO 5 DEPENDING ON N.
       01 R2.
           05 N PIC 9.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
*>--- test
*> id: pb1261-depending-not-external
*> rules: [SR-13.18.38.3-21]
*> portable: unverified
*>---
      *> kb/Work PB1261 - ISO 13.18.38.3 SR21: in a record description entry containing the EXTERNAL
      *> clause, "data-name-1 shall reference a data item possessing the external attribute". N is
      *> internal (8.6.3), so two programs sharing E could disagree about its length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1261N21.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 E EXTERNAL.
           05 T PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
*>--- test
*> id: pb5797-depending-container-counter-external
*> rules: [SR-13.18.38.3-21]
*> portable: unverified
*>---
      *> kb/Work PB5797 - ISO 13.18.38.3 SR21: in an EXTERNAL record data-name-1 "shall reference a data
      *> item possessing the external attribute that is described in the same data division". NE has the
      *> external attribute but is described in the CONTAINING program's data division.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5797OE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NREC EXTERNAL GLOBAL.
           05 NE PIC 9.
       PROCEDURE DIVISION.
       P1.
           MOVE 2 TO NE
           CALL "PB5797IE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5797IE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E EXTERNAL.
           05 T PIC X OCCURS 1 TO 5 TIMES DEPENDING ON NE.
       PROCEDURE DIVISION.
       Q1.
           EXIT PROGRAM.
       END PROGRAM PB5797IE.
       END PROGRAM PB5797OE.
*>--- test
*> id: pb1262-constant-record-occurs-step-depending
*> rules: [SR-13.18.38.3-23]
*> portable: unverified
*>---
      *> kb/Work PB1262 - SR23 - the DEPENDING phrase in its Format 3 (STEP) spelling, which the data division parses, subordinate to a CONSTANT RECORD.
      *>   cite.py --check 13.18.38.3 "The DEPENDING phrase shall not be specified in any data item subordinate to a data item described with the CONSTANT RECORD clause" -> OK
      *> COBOL1549 (constant-record-rule). The positive twin is conformance/2002/pb1262_constant_record_fixed_table.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1262N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 C CONSTANT RECORD.
          05 T PIC X VALUE "A" OCCURS 1 TO 5 DEPENDING ON N STEP 1.
       PROCEDURE DIVISION.
           DISPLAY C.
           STOP RUN.
*>--- test
*> id: pb565-report-line-step-required
*> rules: [SR-13.18.38.3-25]
*> portable: unverified
*>---
*> ⛔ AN ABSOLUTE LINE CLAUSE ON A REPEATING ENTRY REQUIRES THE STEP PHRASE (kb/Work PB565). ISO/IEC 1989:2023
*> §2023:13.18.38.3 SR25: "The STEP phrase shall be specified if the entry: a) contains an absolute LINE clause, or
*> b) has an entry with an absolute LINE clause subordinate to it, or c) contains an absolute COLUMN clause, or
*> d) is subordinate to an entry with a LINE clause and has an entry with an absolute COLUMN clause subordinate
*> to it." Without integer-3 §2023:13.18.38.4 GR12 gives the repetitions no vertical interval at all — GR12's closing
*> sentence takes it "from the relative LINE or COLUMN numbers … specified in the corresponding report section
*> entries", and an ABSOLUTE line number supplies none — so all three occurrences would print on line 5.
*>
*> The leg under test is SR25a, the entry's OWN absolute LINE clause. Its sibling SR25b (an absolute LINE
*> clause SUBORDINATE to the repeating entry) reports the same way. Diagnostic COBOL2021, the report-writer
*> OCCURS syntax-rule family. Adding STEP 2 makes the same source conforming: lines 5, 7, 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB565LSR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb565lsr.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-LSR.
       REPORT SECTION.
       RD  R-LSR PAGE LIMIT IS 20 LINES.
       01  D-LSR TYPE DE.
           03  LINE 5 OCCURS 3 TIMES.
               05  COLUMN 1 PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-LSR.
           GENERATE D-LSR.
           TERMINATE R-LSR.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1264-occurs-dynamic-from-above-maximum
*> rules: [SR-13.18.38.3-28, SR-13.18.38.3-29]
*> portable: unverified
*>---
      *> kb/Work PB1264 - ISO 13.18.38.3 SR29: "The implementor shall
      *>   specify a maximum permissible value for integer-4 and
      *>   integer-5. Their values shall not exceed this maximum value."
      *>   This implementation's maximum is 1,073,741,823 (docs/
      *>   CONFORMANCE.md DOC-A.1-60), so FROM 1073741824 is refused
      *>   COBOL2647; it used to compile and give the table capacity 0.
      *> cite.py --check 13.18.38.3 "The implementor shall specify a
      *>   maximum permissible value for integer-4 and integer-5" -> OK
      *>   13.18.38.3 29)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1264A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T PIC X OCCURS DYNAMIC CAPACITY IN C FROM 1073741824.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1264_occurs_dynamic_maximum_is_legal
*> rules: [SR-13.18.38.3-29]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1264 - ISO 13.18.38.3 SR29: integer-4 and integer-5 may not
      *>   exceed the implementor's maximum (1,073,741,823 here, docs/
      *>   CONFORMANCE.md DOC-A.1-60). The maximum ITSELF is legal: TO
      *>   1073741823 states the highest capacity the table may ever have
      *>   and allocates nothing (the capacity is FROM 2).
      *> cite.py --check 13.18.38.3 "The implementor shall specify a
      *>   maximum permissible value for integer-4 and integer-5" -> OK
      *>   13.18.38.3 29)
      *> Derivation: the program compiles and its capacity register C is 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1264C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T PIC X OCCURS DYNAMIC CAPACITY IN C FROM 2 TO 1073741823.
       PROCEDURE DIVISION.
           DISPLAY "C=" C
           GOBACK.
END PROGRAM PB1264C.
*>--- test
*> id: pb1264-capacity-register-named-like-a-file
*> rules: [SR-13.18.38.3-30]
*> portable: unverified
*>---
      *> kb/Work PB1264 - ISO 13.18.38.3 SR30: "Data-name-3 shall not be
      *>   defined elsewhere in the source element" - and 8.3.2.2: a given
      *>   user-defined word "may be used as only one type of user-defined
      *>   word". F is a FILE-NAME below; the CAPACITY register written F
      *>   is a data-name (SR30 defines it as one), so the ONE user-word
      *>   declaration funnel refuses it COBOL2692 (the check used to
      *>   consult only the data-name index and the other registers, then
      *>   a hand-written file-name scan beside them).
      *> cite.py --check 13.18.38.3 "Data-name-3 shall not be defined
      *>   elsewhere in the source element" -> OK  13.18.38.3 30)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1264B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1264.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X.
       WORKING-STORAGE SECTION.
       01 R.
          05 T PIC X OCCURS DYNAMIC CAPACITY IN F.
       PROCEDURE DIVISION.
           STOP RUN.
