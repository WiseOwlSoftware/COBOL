*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb236-unlock-undeclared-file-unreached
*> rules: [FMT-14.9.47.2]
*> portable: unverified
*>---
*> kb/Work PB236 - the same 8.4.2.1 verdict as the OPEN case, on an UNREACHED path and through a DIFFERENT
*> one of the seven sites, so the fixture proves the resolution step is SHARED and not per-verb. Before the
*> fix this program compiled AND ran to normal completion printing nothing about NOSUCH at all.
*> UNLOCK is a COBOL-2002 introduction (14.9.47), so the *reject-at* list starts at 2002: at --std 85 the
*> statement draws the introduction gate instead, which is a different rule and a different fixture's job.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB236UNLKUND.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-X PIC X(5).
PROCEDURE DIVISION.
MAIN.
    GO TO SKIPPER.
    UNLOCK NOSUCH.
SKIPPER.
    STOP RUN.
*>--- test
*> id: pb6119-unlock-bare-verb
*> rules: [FMT-14.9.47.2]
*> portable: unverified
*>---
*> kb/Work PB6119. §2023:14.9.47.2 prints 'UNLOCK file-name-1 { RECORD | RECORDS }', file-name-1 required. UNLOCK is a reserved word from COBOL-2002 (§2002:8.9; §2023:8.9),
*> so from there 'UNLOCK.' cannot be a paragraph header and is the UNLOCK statement without its operand (a COBOL-85 program may name a paragraph
*> UNLOCK, so 85 is not refused here). The parser weighed the paragraph header against the statement and the report named no statement. WHAT THIS PINS: the refusal names the UNLOCK statement and the operand it still needs (COBOL5506, 'ends the UNLOCK
*> statement where an operand is still due'), not the bare COBOL0001 "cannot parse construct near '.'". The case fails if the bare error returns.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6119U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       01  I PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           UNLOCK.
           STOP RUN.
*>--- test
*> id: unlock_below_2002
*> rules: [FMT-14.9.47.2]
*> portable: unverified
*>---
      *> UNLOCK (ISO §2023:14.9.47) is a COBOL-2002 introduction. Residue migration #5
      *> (DESIGN-version-conformance-pipeline.md): the parse-time {is2002()}? predicate AND the reverse-signature
      *> ReservedWordEditionHints arm are GONE — UNLOCK now parses at all editions (superset) and the introduction
      *> gate is enforced at BIND (BindUnlock → ConstructRegistry.Check(UnlockStatement2002)), so below 2002 it is
      *> an exact COBOL0900 with the construct identity known, not a post-hoc guess.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ULB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ulb.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(8).
       PROCEDURE DIVISION.
       M. UNLOCK F. STOP RUN.
*>--- test
*> id: unlock-record-sort-file
*> rules: [SR-14.9.47.3-1]
*> portable: unverified
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGSR1R.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT S ASSIGN TO "s.dat".
DATA DIVISION.
FILE SECTION.
SD S.
01 SR PIC X(8).
PROCEDURE DIVISION.
MAIN.
    UNLOCK S RECORD.
    STOP RUN.
*>--- test
*> id: unlock-records-sort-file
*> rules: [SR-14.9.47.3-1]
*> portable: unverified
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGSR1S.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT S ASSIGN TO "s.dat".
DATA DIVISION.
FILE SECTION.
SD S.
01 SR PIC X(8).
PROCEDURE DIVISION.
MAIN.
    UNLOCK S RECORDS.
    STOP RUN.
*>--- test
*> id: unlock-sort-file
*> rules: [SR-14.9.47.3-1]
*> portable: unverified
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGSR1.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT S ASSIGN TO "s.dat".
DATA DIVISION.
FILE SECTION.
SD S.
01 SR PIC X(8).
PROCEDURE DIVISION.
MAIN.
    UNLOCK S.
    STOP RUN.
*>--- test
*> id: apply-commit-unlock
*> rules: [SR-14.9.47.3-2, SR-9.1.16-p6]
*> portable: unverified
*>---
*> THE WITNESS FOR SR-14.9.47.3-2.
*> THE RULE (ISO 14.9.47.3 SR2): "File-name-1 shall not be a file specified in an APPLY COMMIT clause."
*> SINCE kb/Work PB3338 THE ANTECEDENT IS REACHABLE: the APPLY COMMIT clause (Annex A.4.3 item 2) is accepted for
*> a RELATIVE or INDEXED file, so this program, written in the rule's OWN forbidden shape over a RELATIVE file, is
*> refused by the rule itself (COBOL2974, DataBinder.ScreenApplyCommitSubject) in the strict lane and under
*> --permissive alike (ApplyCommitSubjectRuleTests). Until PB3338 the row was recorded CONFORMS as vacuously
*> satisfied (kb/Work PB371, owner 2026-09-02) and this fixture pinned the clause's decline. The file here is
*> RELATIVE; the rule is the same for a SEQUENTIAL file, which APPLY COMMIT admits too (kb/Work PB3340).
*> THE FORMAT IS `UNLOCK file-name-1 [ RECORD | RECORDS ]` - square brackets, NO `ALL` (`UNLOCK F ALL RECORDS`
*> is a GnuCOBOL extension, not ISO).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCUNLCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "apcunlck.dat"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
           OPEN INPUT F.
           UNLOCK F RECORDS.
           CLOSE F.
           STOP RUN.
