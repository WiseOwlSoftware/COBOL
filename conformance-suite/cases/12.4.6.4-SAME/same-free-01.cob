*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5025_files_named_apply_commit
*> rules: [GR-12.4.6.4.4-2]
*> accept: [2002, 2014]
*> portable: unverified
*>---
*> kb/Work PB5025 - below COBOL-2023, APPLY and COMMIT are user-defined words: neither is in the ISO/IEC 1989:2002
*> or 2014 reserved-word list, APPLY is a COBOL-2023 context-sensitive word (ISO 2023 8.10, "APPLY | I-O-CONTROL
*> paragraph") and COMMIT a word 2023 reserves. The grammar spells the 2023 APPLY COMMIT clause at every edition and
*> the conformance pass refuses it below 2023 by its edition, so this program pins that two files NAMED APPLY and
*> COMMIT, written in the one I-O-CONTROL clause where the clause's spelling `APPLY COMMIT` appears verbatim, keep
*> their reading as file-names: `SAME RECORD AREA FOR APPLY COMMIT.` is a SAME clause naming two files.
*> It fails if APPLY COMMIT is read as the 2023 clause (a COBOL0900 refusal, or a SAME clause of one file).
*>
*> The values come from ISO 2023 12.4.6.4.4 GR2: "A record-area format SAME clause specifies that two or more files
*> referenced by file-name-1, file-name-2 are to share a memory area for processing the current logical record ...
*> This is equivalent to an implicit redefinition of the area with records aligned on the leftmost byte position."
*> With both files open, a MOVE to APPLY's record is the content of COMMIT's record: C=PB5025 on both lines, and
*> the record WRITTEN through COMMIT (that shared content) is the one COMMIT's file READs back: READ C=PB5025.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5025AC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT APPLY ASSIGN TO "pb5025ac-a.dat"
        ORGANIZATION IS SEQUENTIAL.
    SELECT COMMIT ASSIGN TO "pb5025ac-c.dat"
        ORGANIZATION IS SEQUENTIAL.
I-O-CONTROL.
    SAME RECORD AREA FOR APPLY COMMIT.
DATA DIVISION.
FILE SECTION.
FD APPLY.
01 APPLY-REC PIC X(6).
FD COMMIT.
01 COMMIT-REC PIC X(6).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT APPLY
    OPEN OUTPUT COMMIT
    MOVE "PB5025" TO APPLY-REC
    DISPLAY "A=" APPLY-REC " C=" COMMIT-REC
    WRITE COMMIT-REC
    CLOSE APPLY
    CLOSE COMMIT
    OPEN INPUT COMMIT
    MOVE SPACES TO COMMIT-REC
    READ COMMIT AT END DISPLAY "EOF" END-READ
    DISPLAY "READ C=" COMMIT-REC
    CLOSE COMMIT
    GOBACK.
END PROGRAM PB5025AC.
*>--- test
*> id: pb1087-same-file-area-partly-in-sort-area
*> rules: [SR-12.4.6.4.3-10]
*> portable: unverified
*>---
      *> kb/Work PB1087 - F1 is in a file-area clause with F2 and in a sort-merge-area clause WITHOUT F2.
      *>   cite.py --check 12.4.6.4.3 "If a file-name that represents a file other than a sort or merge file is specified in a file-area format SAME clause and in one or more" -> OK
      *> COBOL2738 (same-clause-rule). The positive twin is conformance/2002/pb1087_same_clauses_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N11.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1087N111.dat".
           SELECT F2 ASSIGN TO "PB1087N112.dat".
           SELECT F3 ASSIGN TO "PB1087N113.dat".
           SELECT S1 ASSIGN TO "PB1087N11s.dat".
           SELECT R1 ASSIGN TO "PB1087N11r.dat".
       I-O-CONTROL.
           SAME AREA FOR F1 F2
           SAME SORT AREA FOR S1 F1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       FD F3.
       01 F3-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       FD R1 REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "RAN".
           STOP RUN.
*>--- test
*> id: apply-commit-same-area
*> rules: [SR-12.4.6.4.3-11]
*> portable: unverified
*>---
*> THE WITNESS FOR SR-12.4.6.4.3-11.
*> THE RULE (ISO 12.4.6.4.3 SR11): "A file or record area that is subject to an APPLY COMMIT clause shall not
*> be specified with another file or record area that is not subject to an APPLY COMMIT clause."
*> Hence the shape below: a SAME RECORD AREA over F and G, with only F in the APPLY COMMIT clause.
*> SINCE kb/Work PB3338 THE ANTECEDENT IS REACHABLE: the APPLY COMMIT clause (Annex A.4.3 item 2) is accepted for
*> a RELATIVE or INDEXED file, so this program, written in the rule's OWN forbidden shape over a RELATIVE file, is
*> refused by the rule itself (COBOL2974, DataBinder.ScreenApplyCommitSubject) in the strict lane and under
*> --permissive alike (ApplyCommitSubjectRuleTests). Until PB3338 the row was recorded CONFORMS as vacuously
*> satisfied (kb/Work PB371, owner 2026-09-02) and this fixture pinned the clause's decline. The file here is
*> RELATIVE; the rule is the same for a SEQUENTIAL file, which APPLY COMMIT admits too (kb/Work PB3340).
*> GR-12.4.6.4.4-3 is a different shape (BOTH files subject to commit and rollback) and a general rule about
*> the area's use while the clause is active, not this syntax rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCSAMEA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "apcsame1.dat"
               ORGANIZATION IS RELATIVE.
           SELECT G ASSIGN TO "apcsame2.dat"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           SAME RECORD AREA FOR F G.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       FD G.
       01 G-REC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: pb1087-same-report-file-record-area
*> rules: [SR-12.4.6.4.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1087 - the report file R1 in a record-area format clause.
      *>   cite.py --check 12.4.6.4.3 "A given file-name that represents a report file may be specified in one file-area format SAME clause" -> OK
      *> COBOL2738 (same-clause-rule). The positive twin is conformance/2002/pb1087_same_clauses_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1087N31.dat".
           SELECT F2 ASSIGN TO "PB1087N32.dat".
           SELECT F3 ASSIGN TO "PB1087N33.dat".
           SELECT S1 ASSIGN TO "PB1087N3s.dat".
           SELECT R1 ASSIGN TO "PB1087N3r.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 R1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       FD F3.
       01 F3-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       FD R1 REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "RAN".
           STOP RUN.
*>--- test
*> id: pb1087-same-report-file-two-file-areas
*> rules: [SR-12.4.6.4.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1087 - the report file R1 in TWO file-area format clauses.
      *>   cite.py --check 12.4.6.4.3 "A given file-name that represents a report file may be specified in one file-area format SAME clause" -> OK
      *> COBOL2738 (same-clause-rule). The positive twin is conformance/2002/pb1087_same_clauses_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1087N41.dat".
           SELECT F2 ASSIGN TO "PB1087N42.dat".
           SELECT F3 ASSIGN TO "PB1087N43.dat".
           SELECT S1 ASSIGN TO "PB1087N4s.dat".
           SELECT R1 ASSIGN TO "PB1087N4r.dat".
       I-O-CONTROL.
           SAME AREA FOR F1 R1
           SAME AREA FOR R1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       FD F3.
       01 F3-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       FD R1 REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "RAN".
           STOP RUN.
*>--- test
*> id: pb1087-same-plain-file-two-file-areas
*> rules: [SR-12.4.6.4.3-7]
*> portable: unverified
*>---
      *> kb/Work PB1087 - the plain file F1 in TWO file-area format clauses.
      *>   cite.py --check 12.4.6.4.3 "A given file-name that represents a file other than a report file or a sort or merge file may be specified in one file-area format" -> OK
      *> COBOL2738 (same-clause-rule). The positive twin is conformance/2002/pb1087_same_clauses_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N7.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1087N71.dat".
           SELECT F2 ASSIGN TO "PB1087N72.dat".
           SELECT F3 ASSIGN TO "PB1087N73.dat".
           SELECT S1 ASSIGN TO "PB1087N7s.dat".
           SELECT R1 ASSIGN TO "PB1087N7r.dat".
       I-O-CONTROL.
           SAME AREA FOR F1 F2
           SAME AREA FOR F1 F3.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       FD F3.
       01 F3-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       FD R1 REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "RAN".
           STOP RUN.
*>--- test
*> id: pb1087-same-plain-file-two-record-areas
*> rules: [SR-12.4.6.4.3-7]
*> portable: unverified
*>---
      *> kb/Work PB1087 - the plain file F1 in TWO record-area format clauses.
      *>   cite.py --check 12.4.6.4.3 "A given file-name that represents a file other than a report file or a sort or merge file may be specified in one file-area format" -> OK
      *> COBOL2738 (same-clause-rule). The positive twin is conformance/2002/pb1087_same_clauses_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1087N81.dat".
           SELECT F2 ASSIGN TO "PB1087N82.dat".
           SELECT F3 ASSIGN TO "PB1087N83.dat".
           SELECT S1 ASSIGN TO "PB1087N8s.dat".
           SELECT R1 ASSIGN TO "PB1087N8r.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2
           SAME RECORD AREA FOR F1 F3.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       FD F3.
       01 F3-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       FD R1 REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "RAN".
           STOP RUN.
*>--- test
*> id: pb1087-same-sort-area-without-sort-file
*> rules: [SR-12.4.6.4.3-8]
*> portable: unverified
*>---
      *> kb/Work PB1087 - a SAME SORT AREA clause over two plain files.
      *>   cite.py --check 12.4.6.4.3 "At least one file-name specified in a sort-merge-area format SAME clause shall represent a sort or merge file" -> OK
      *> COBOL2738 (same-clause-rule). The positive twin is conformance/2002/pb1087_same_clauses_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N9.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1087N91.dat".
           SELECT F2 ASSIGN TO "PB1087N92.dat".
           SELECT F3 ASSIGN TO "PB1087N93.dat".
           SELECT S1 ASSIGN TO "PB1087N9s.dat".
           SELECT R1 ASSIGN TO "PB1087N9r.dat".
       I-O-CONTROL.
           SAME SORT AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       FD F3.
       01 F3-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       FD R1 REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "RAN".
           STOP RUN.
*>--- test
*> id: pb1087-same-file-area-partly-in-record-area
*> rules: [SR-12.4.6.4.3-9]
*> portable: unverified
*>---
      *> kb/Work PB1087 - F1 is in a file-area clause with F2 and in a record-area clause WITHOUT F2.
      *>   cite.py --check 12.4.6.4.3 "If one or more file-names specified in a file-area format SAME clause are also specified in a record-area format SAME clause" -> OK
      *> COBOL2738 (same-clause-rule). The positive twin is conformance/2002/pb1087_same_clauses_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N10.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1087N101.dat".
           SELECT F2 ASSIGN TO "PB1087N102.dat".
           SELECT F3 ASSIGN TO "PB1087N103.dat".
           SELECT S1 ASSIGN TO "PB1087N10s.dat".
           SELECT R1 ASSIGN TO "PB1087N10r.dat".
       I-O-CONTROL.
           SAME AREA FOR F1 F2
           SAME RECORD AREA FOR F1 F3.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       FD F3.
       01 F3-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       FD R1 REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "RAN".
           STOP RUN.
