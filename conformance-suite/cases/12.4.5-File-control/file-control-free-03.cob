*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb742-record-key-no-organization-clause
*> rules: [SR-12.4.5.2-8]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.2 SR8 sentence 1, reached through 12.4.5.10.3 GR6 - "When the ORGANIZATION
*> clause is not specified, sequential organization with the RECORD SEQUENTIAL phrase is implied."
*> ⛔ THIS IS THE SHAPE THAT MATTERS. It is not a contrived spelling: an entry written without an
*> ORGANIZATION clause at all is record sequential by GR6, so a RECORD KEY clause on it specifies
*> Format 1 for a file that is not indexed. The diagnostic must NAME the omission - a message that
*> only said "this file is sequential" would name something the source does not contain (PB742).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB742NOORG.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN TO "pb742noorg.dat"
        RECORD KEY IS SQ-KEY.
DATA DIVISION.
FILE SECTION.
FD SQF.
01 SQ-REC.
   05 SQ-KEY PIC X(5).
   05 SQ-DATA PIC X(5).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT SQF
    CLOSE SQF
    STOP RUN.
*>--- test
*> id: pb742-record-key-on-sequential-file
*> rules: [SR-12.4.5.2-8]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.2 SR8 sentence 1 - "Format 1 shall be specified only for an indexed file."
*> The RECORD KEY clause appears ONLY in the 12.4.5.1 Format 1 (indexed) file control entry, so
*> writing it specifies Format 1; this entry's ORGANIZATION clause says SEQUENTIAL, so the file is
*> not an indexed file. Before kb/Work PB742 this compiled with zero diagnostics of any severity:
*> the key name resolved, was stored on the FileModel, and then nothing read it, because every key
*> consumer is on a path a sequential file never enters.
*> Edition-invariant: the RECORD KEY clause and its format rule predate COBOL-85 and no
*> docs/VERSION_CHANGE_REFERENCE.md row touches 12.4.5.2, so all four editions reject.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB742SEQRK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN TO "pb742seqrk.dat"
        ORGANIZATION IS SEQUENTIAL
        RECORD KEY IS SQ-KEY.
DATA DIVISION.
FILE SECTION.
FD SQF.
01 SQ-REC.
   05 SQ-KEY PIC X(5).
   05 SQ-DATA PIC X(5).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT SQF
    CLOSE SQF
    STOP RUN.
*>--- test
*> id: pb742-relative-format-on-sort-merge-entry
*> rules: [SR-12.4.5.2-9]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.2 SR9 sentence 2, and the case NO KEY-CLAUSE row could ever reach: this
*> entry writes no key clause at all. It specifies 12.4.5.1's Format 2 solely by its ORGANIZATION
*> clause - "[ ORGANIZATION IS ] RELATIVE" appears in Format 2 and nowhere else - while an SD
*> describes the file. That is why the screen has a rule stated about the ENTRY rather than about
*> one operand of it (kb/Work PB742); a per-clause screen would have shipped this silently.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB742SDREL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SRT ASSIGN TO "pb742sdrel.tmp"
        ORGANIZATION IS RELATIVE.
DATA DIVISION.
FILE SECTION.
SD SRT.
01 SR-REC.
   05 SR-KEY PIC X(5).
   05 SR-DATA PIC X(5).
PROCEDURE DIVISION.
MAIN.
    DISPLAY "UNREACHED"
    STOP RUN.
*>--- test
*> id: pb742-relative-key-on-sequential-file
*> rules: [SR-12.4.5.2-9]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.2 SR9 sentence 1 - "Format 2 shall be specified only for a relative file."
*> SR8's twin one format over: the RELATIVE KEY clause appears only in the 12.4.5.1 Format 2
*> (relative) entry, so writing it on a sequential file specifies Format 2 for a file the rule does
*> not admit. It is in the same change set as SR8 deliberately: a rule set with one member enforced
*> is exactly the shape in which the missing member hides (kb/Work PB742).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB742SEQRL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RLF ASSIGN TO "pb742seqrl.dat"
        ORGANIZATION IS SEQUENTIAL
        RELATIVE KEY IS WS-RK.
DATA DIVISION.
FILE SECTION.
FD RLF.
01 RL-REC PIC X(10).
WORKING-STORAGE SECTION.
01 WS-RK PIC 9(4).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT RLF
    CLOSE RLF
    STOP RUN.
*>--- test
*> id: pb692-access-random-line-sequential
*> rules: [SR-12.4.5.5.2-2]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.5.2 syntax rule 2 on the OTHER sequential organization. That a LINE
*> SEQUENTIAL file IS "a sequential file" in SR2's sense is DERIVED, not assumed: 12.4.5.10.3
*> general rule 2 puts the LINE SEQUENTIAL phrase in the ORGANIZATION clause, that clause is
*> written only in the Format 3 file control entry, and 12.4.5.2 syntax rule 11 says "Format 3
*> shall be specified only for a sequential file or a report file" -- so RANDOM is closed out
*> of it exactly as it is for record sequential (and Format 3's own general format admits only
*> [ ACCESS MODE IS SEQUENTIAL ]).
*> reject-at names 2023 ALONE. ORGANIZATION IS LINE SEQUENTIAL is a COBOL-2023 introduction
*> (the Foreword's list of the main changes over ISO/IEC 1989:2014; constructs.json row
*> file-organization-line-sequential-2023), so at 85, 2002 and 2014 this source is rejected by
*> the edition gate on the ORGANIZATION clause (COBOL0900, kb/Work PB688) and 12.4.5.5.2
*> syntax rule 2 never gets to speak. 2023 is the only edition at which the organization exists,
*> so it is the only edition at which this rule is the operative one. COBOL1858 (kb/Work PB692).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB692N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb692n4.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               ACCESS MODE IS RANDOM.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT F.
           CLOSE F.
           STOP RUN.
