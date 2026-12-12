*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1238-fd-file-control-clause
*> rules: [SR-13.4.5.3-5, FMT-13.4.5.2]
*> portable: unverified
*>---
      *> A FILE CONTROL ENTRY CLAUSE WRITTEN IN THE FILE DESCRIPTION ENTRY (kb/Work PB1238,
      *> PB1081). ORGANIZATION, ACCESS MODE, RECORD KEY, ALTERNATE RECORD KEY and FILE
      *> STATUS are clauses of the file control entry (ISO/IEC 1989:2023 §2023:12.4.5.1); none
      *> of the three rendered §2023:13.4.5.2 file description formats contains them. Until
      *> PB1238 they parsed and were silently DROPPED — this FD compiled to a sequential
      *> connector and FS was never set. Refused by name, COBOL2604.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1238FC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1238fc.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F ORGANIZATION IS RELATIVE FILE STATUS IS FS.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
*>--- test
*> id: pb1238-fd-linage-relative
*> rules: [SR-13.4.5.3-5, SR-13.4.5.3-7]
*> portable: unverified
*>---
      *> A LINAGE CLAUSE ON A RELATIVE FILE'S DESCRIPTION ENTRY (kb/Work PB1238, PB865).
      *> ISO/IEC 1989:2023 §2023:13.4.5.3 SR7: "Format 2 is the file description entry for a
      *> relative file or an indexed file", and the rendered §2023:13.4.5.2 Format 2 prints only
      *> IS EXTERNAL, IS GLOBAL, BLOCK CONTAINS and the record-clause — no linage-clause.
      *> Until PB1238 the clause bound a logical page no relative connector ever drives,
      *> so LINAGE-COUNTER never moved; now COBOL2604 refuses it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1238NL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1238nl.dat" ORGANIZATION RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD F LINAGE IS 20 LINES.
       01 R PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
*>--- test
*> id: pb345-indexed-no-record
*> rules: [SR-13.4.5.3-7]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 §2023:13.4.5.3 syntax rule 7: "Format 2 is the file description entry for
*> a relative file or an indexed file. For an indexed file, one or more record description
*> entries shall be associated with the file description entry."
*> SR3's permission to omit them is a FORMATS 1 AND 2 rule; SR7 takes it back for INDEXED
*> alone, because §2023:12.4.5.12.3 SR2 requires the RECORD KEY operand to "reference a data
*> item ... within a record description entry associated with the file-name specified in
*> this file control entry" -- and there is none here.
*> The RELATIVE twin of this same shape is LEGAL and is exercised positively by
*> conformance/2023/pb345_record_less_fd_area. kb/Work PB345 -> COBOL1837.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB345N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT I1 ASSIGN TO "pb345n3.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IK
               FILE STATUS IS IS-1.
       DATA DIVISION.
       FILE SECTION.
       FD  I1 RECORD CONTAINS 10 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  IK   PIC X(4).
       01  IS-1 PIC XX.
       01  W    PIC X(10).
       PROCEDURE DIVISION.
           OPEN INPUT I1.
           READ I1 INTO W INVALID KEY CONTINUE END-READ.
           CLOSE I1.
           STOP RUN.
*>--- test
*> id: pb1171-report-fd-record-entry
*> rules: [SR-13.4.5.3-8, SR-14.9.51.3-12]
*> portable: unverified
*>---
      *> kb/Work PB1171 - a record description entry under the file
      *> description entry of a REPORT file, and a WRITE of it.
      *> RULE (13.4.5.3 SR8): "Format 3 is the file description entry
      *> for a report file. No record description entries or constant
      *> entries shall be associated with the file description entry for
      *> a report file."
      *> RULE (14.9.51.3 SR12): "The file description entry associated
      *> with the write file shall not contain the REPORT clause"
      *> cite.py --check 13.4.5.3 "No record description entries or
      *>   constant entries shall be associated with the file description
      *>   entry for a report file." -> OK 8)
      *> cite.py --check 14.9.51.3 "The file description entry
      *>   associated with the write file shall not contain the REPORT
      *>   clause" -> OK 12)
      *> Before the fix this compiled and the WRITE injected INJECTED
      *> between the report's HELLO lines. The entry is COBOL2578;
      *> the WRITE is COBOL2577 as well.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1171N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1171N3.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RPT.
       01 PR PIC X(10).
       REPORT SECTION.
       RD RPT PAGE LIMIT 60.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPF
           INITIATE RPT
           GENERATE DL
           MOVE "INJECTED" TO PR
           WRITE PR
           GENERATE DL
           TERMINATE RPT
           CLOSE RPF
           STOP RUN.
*>--- test
*> id: pb1171-report-file-io-reference
*> rules: [SR-13.4.5.3-9, SR-13.18.46.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1171 - a REPORT file's name referenced by statements
      *> 13.4.5.3 SR9 does not list: READ, START, UNLOCK, DELETE FILE.
      *> RULE (13.4.5.3 SR9): "The subject of a file description entry
      *> that specifies a REPORT clause may be referenced in the
      *> procedure division only by the USE statement, the WHEN phrase
      *> of a PERFORM statement, the CLOSE statement, or the OPEN
      *> statement with the OUTPUT or EXTEND phrase."
      *> cite.py --check 13.4.5.3 "The subject of a file description
      *>   entry that specifies a REPORT clause may be referenced in the
      *>   procedure division only by the USE statement" -> OK 9)
      *> Before the fix only OPEN INPUT / I-O was refused (COBOL2371);
      *> each statement below compiled and ran. Each is COBOL2577.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1171N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1171N1.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 W PIC X(5).
       REPORT SECTION.
       RD RPT PAGE LIMIT 60.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPF
           READ RPF INTO W
           START RPF FIRST
           UNLOCK RPF
           CLOSE RPF
           DELETE FILE RPF
           STOP RUN.
*>--- test
*> id: pb6488-s2-report-file-ref-2002
*> rules: [SR-13.4.5.3-9, SR-13.18.46.3-3]
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb1171-report-file-io-reference, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> kb/Work PB1171 - a REPORT file's name referenced by statements
      *> 13.4.5.3 SR9 does not list: READ, START, UNLOCK, DELETE FILE.
      *> RULE (13.4.5.3 SR9): "The subject of a file description entry
      *> that specifies a REPORT clause may be referenced in the
      *> procedure division only by the USE statement, the WHEN phrase
      *> of a PERFORM statement, the CLOSE statement, or the OPEN
      *> statement with the OUTPUT or EXTEND phrase."
      *> cite.py --check 13.4.5.3 "The subject of a file description
      *>   entry that specifies a REPORT clause may be referenced in the
      *>   procedure division only by the USE statement" -> OK 9)
      *> Before the fix only OPEN INPUT / I-O was refused (COBOL2371);
      *> each statement below compiled and ran. Each is COBOL2577.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2REPORTFILEREF2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "P6488S2REPORTFILEREF2002.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 W PIC X(5).
       REPORT SECTION.
       RD RPT PAGE LIMIT 60.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPF
           READ RPF INTO W
           START RPF FIRST
           UNLOCK RPF
           CLOSE RPF
           DELETE FILE RPF
           STOP RUN.
*>--- test
*> id: pb1171-sort-merge-report-file
*> rules: [SR-13.4.5.3-9, SR-14.9.24.3-9, SR-14.9.40.3-8]
*> portable: unverified
*>---
      *> kb/Work PB1171 - a REPORT file named as a SORT GIVING file and
      *> as a MERGE USING file.
      *> RULE (14.9.40.3 SR8): "File-name-2 and file-name-3 shall be
      *> described in a file description entry that is not for a report
      *> file and is not a sort-merge file description entry."
      *> RULE (14.9.24.3 SR9): "File-name-2, file-name-3, and file-name-4
      *> shall be described in a file description entry that is not for
      *> a report file and is not a sort-merge file description entry."
      *> cite.py --check 14.9.40.3 "File-name-2 and file-name-3 shall be
      *>   described in a file description entry that is not for a
      *>   report file" -> OK 8)
      *> cite.py --check 14.9.24.3 "File-name-2, file-name-3, and
      *>   file-name-4 shall be described in a file description entry
      *>   that is not for a report file" -> OK 9)
      *> Before the fix only the sort-merge half was asked; both
      *> statements compiled clean. Each is COBOL2577.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1171N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1171N2.RPT".
           SELECT IN1 ASSIGN TO "PB1171N2.IN1".
           SELECT IN2 ASSIGN TO "PB1171N2.IN2".
           SELECT SW ASSIGN TO "PB1171N2.SW".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RPT.
       FD IN1.
       01 IN1-REC PIC X(3).
       FD IN2.
       01 IN2-REC PIC X(3).
       SD SW.
       01 SW-REC.
          05 K1 PIC X(3).
       REPORT SECTION.
       RD RPT PAGE LIMIT 60.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           SORT SW ASCENDING K1 USING IN1 GIVING RPF
           MERGE SW ASCENDING K1 USING IN1 RPF GIVING IN2
           STOP RUN.
