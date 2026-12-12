*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb773-sd-record-delimiter-clause
*> rules: [SR-12.4.5.2-11]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.2 SR11 sentence 2 - "The associated file description entry shall not be a
*> sort-merge file description entry." The RECORD DELIMITER clause is printed in 12.4.5.1 Format 3
*> (sequential) ALONE, so writing it specifies Format 3, and an SD describes the file. Sentence 1 of
*> the rule is about the file's organization and a sort-merge file has none; this second sentence is
*> the one that speaks about it, which is why the rule is two rows (kb/Work PB773). The clause is
*> otherwise a declined accept-inert clause that draws only a warning, so the refusal below is the
*> program's only error.
*> COBOL1900, not COBOL0863: the subject is the file DESCRIPTION entry.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB773SDRD.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SRT ASSIGN TO "pb773sdrd.tmp"
        RECORD DELIMITER IS STANDARD-1.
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
*> id: pb781-reserve-on-line-sequential
*> rules: [SR-12.4.5.2-12]
*> portable: unverified
*>---
      *> A RESERVE CLAUSE ON A LINE SEQUENTIAL FILE (kb/Work PB781).
      *> ISO/IEC 1989:2023 §2023:12.4.5.2 SR12: "If the LINE SEQUENTIAL phrase of the
      *> ORGANIZATION clause is specified, the RESERVE clause shall not be specified."
      *> The RESERVE clause is written BEFORE the ORGANIZATION clause here, so the screen
      *> must read the whole entry first. LINE SEQUENTIAL is new in ISO/IEC 1989:2023, so
      *> the rule is reachable only there (below it the organization itself is refused).
      *> Refused, COBOL2921.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB781RL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb781rl.txt"
               RESERVE 2 AREAS
               ORGANIZATION LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
*>--- test
*> id: pb781_reserve_beside_line_sequential
*> rules: [SR-12.4.5.2-12]
*> accept: [2023]
*> portable: unverified
*>---
      *> RESERVE IS BARRED ONLY FROM A LINE SEQUENTIAL FILE (kb/Work PB781).
      *> ISO/IEC 1989:2023 §2023:12.4.5.2 SR12: "If the LINE SEQUENTIAL phrase of the
      *> ORGANIZATION clause is specified, the RESERVE clause shall not be specified."
      *> The rule names the LINE SEQUENTIAL phrase, so a RECORD SEQUENTIAL file (RS) and a
      *> file with no ORGANIZATION clause (DS, sequential RECORD SEQUENTIAL by
      *> §2023:12.4.5.10.3 GR6) keep their RESERVE clauses, beside a LINE SEQUENTIAL file (LS)
      *> that has none. Each file is written with one record and read back:
      *> [LS-1][RS-2][DS-3].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB781RS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LS ASSIGN TO "pb781ls.txt"
               ORGANIZATION LINE SEQUENTIAL.
           SELECT RS ASSIGN TO "pb781rs.dat"
               RESERVE 2 AREAS
               ORGANIZATION RECORD SEQUENTIAL.
           SELECT DS ASSIGN TO "pb781ds.dat"
               RESERVE 3 AREAS.
       DATA DIVISION.
       FILE SECTION.
       FD LS.
       01 LS-REC PIC X(4).
       FD RS.
       01 RS-REC PIC X(4).
       FD DS.
       01 DS-REC PIC X(4).
       PROCEDURE DIVISION.
           OPEN OUTPUT LS RS DS
           MOVE "LS-1" TO LS-REC
           WRITE LS-REC
           MOVE "RS-2" TO RS-REC
           WRITE RS-REC
           MOVE "DS-3" TO DS-REC
           WRITE DS-REC
           CLOSE LS RS DS
           OPEN INPUT LS RS DS
           READ LS
           READ RS
           READ DS
           DISPLAY "[" LS-REC "][" RS-REC "][" DS-REC "]"
           CLOSE LS RS DS
           GOBACK.
END PROGRAM PB781RS.
*>--- test
*> id: pb773-sd-file-status-clause
*> rules: [SR-12.4.5.2-13]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.2 SR13 - "Format 4 shall be specified only for a sort-merge file. The
*> associated file description entry shall be a sort-merge file description entry." 12.4.5.1 prints
*> Format 4 (sort-merge) as SELECT [OPTIONAL], ASSIGN and [[ORGANIZATION IS] SEQUENTIAL] and NOTHING
*> else, so the file control entry of a file described by an SD cannot write a FILE STATUS clause:
*> that clause is printed in Formats 1 to 3 only, and each of those closes with "The associated file
*> description entry shall not be a sort-merge file description entry" (SR8, SR9, SR11). FILE STATUS
*> belongs to three formats at once and so names none of them; SR13 is the rule that speaks for it.
*> The same holds for ACCESS MODE, LOCK MODE, RESERVE and SHARING - the clause is checked on the
*> ENTRY, so the SORT statement never has to name the file for the program to be refused (kb/Work PB773).
*> COBOL1900: the subject is the file DESCRIPTION entry, not a key clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB773SDFS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SRT ASSIGN TO "pb773sdfs.tmp"
        FILE STATUS IS WS-FS.
DATA DIVISION.
FILE SECTION.
SD SRT.
01 SR-REC.
   05 SR-KEY PIC X(5).
   05 SR-DATA PIC X(5).
WORKING-STORAGE SECTION.
01 WS-FS PIC XX.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "UNREACHED"
    STOP RUN.
*>--- test
*> id: w73b-pb1077-select-without-fd
*> rules: [SR-12.4.5.2-3]
*> portable: unverified
*>---
      *> kb/Work PB1077 - ISO 12.4.5.2 SR3: "For each file-name specified
      *> in a SELECT clause, there shall be a file description entry or a
      *> sort-merge file description entry in the file section of the
      *> factory, function, object, or program in which the SELECT clause
      *> is specified." F2 has neither. Before the fix this compiled clean
      *> and OPEN OUTPUT F2 aborted the run unit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73BSR3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "w73b_sr3a.dat".
           SELECT F2 ASSIGN TO "w73b_sr3b.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT F2.
           CLOSE F2.
           STOP RUN.
*>--- test
*> id: pb850-assign-using-alphanumeric-edited
*> rules: [SR-12.4.5.2-7]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.2 SR7: "Data-name-1 shall reference an alphanumeric data item", and 8.5.2.3
*> is the category alphanumeric. PIC XXXXBXXXX is category ALPHANUMERIC-EDITED (8.5.2.4), a category
*> of its own in 8.5.2.1 Table 2, so it cannot hold the ASSIGN ... USING file name. The screen read
*> the category alone and accepted it (kb/Work PB850).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB850AUAE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN USING FILE-NAME-ITEM
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD SQF.
01 SQ-REC PIC X(10).
WORKING-STORAGE SECTION.
01 FILE-NAME-ITEM PIC XXXXBXXXX VALUE "PB85 AUAE".
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT SQF
    CLOSE SQF
    STOP RUN.
*>--- test
*> id: pb746_assign_using_2002
*> rules: [SR-12.4.5.2-7, GR-12.4.5.3-3, GR-14.9.27.4-26, DOC-A.1-73]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:14.9.27.4 GR26 -> §2023:12.4.5.3 GR3b at the phrase's INTRODUCING edition, 2002. The ASSIGN
      *> clause's USING phrase (dynamic file assignment, §2023:9.1.21) is honoured at --std 2002 exactly as at 2023:
      *> the connector is associated with the physical file named by data-name-1's content at the time of
      *> execution of each OPEN, so one connector writes two files and reads them back (kb/Work PB324).
      *>   cite.py --check 12.4.5.3 "the file connector referenced by file-name-1 is associated with a physical
      *>     file identified by the content of the data item referenced by data-name-1" -> OK §2023:12.4.5.3 GR3b
      *> EDITION, DERIVED (kb/Work PB746; constructs row assign-using-2002, VCR row 7.27): Annex E never names
      *> the phrase, so it predates 2023, and GnuCOBOL's dialect files date it at 2002 (cobol85.conf
      *> assign-using-variable: unconformable; cobol2002.conf: ok). This program was the 85 golden
      *> pb324_assign_using_85, written FROM the undated belief that 85 had the phrase; below 2002 it is now
      *> negative/pb746-assign-using-below-2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB746A2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DYN8 ASSIGN USING WS-NAME
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
           SELECT OPTIONAL CHK8 ASSIGN TO "dyn8.txt"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-CK.
       DATA DIVISION.
       FILE SECTION.
       FD  DYN8.
       01  DYN-REC PIC X(5).
       FD  CHK8.
       01  CHK-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(20) VALUE "pb324c.dat".
       01  WS-ST   PIC XX.
       01  WS-CK   PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT DYN8.
           DISPLAY "OPENC=" WS-ST.
           MOVE "CCCCC" TO DYN-REC.
           WRITE DYN-REC.
           CLOSE DYN8.
           MOVE "pb324d.dat" TO WS-NAME.
           OPEN OUTPUT DYN8.
           DISPLAY "OPEND=" WS-ST.
           MOVE "DDDDD" TO DYN-REC.
           WRITE DYN-REC.
           CLOSE DYN8.
           OPEN INPUT CHK8.
           DISPLAY "CHK=" WS-CK.
           CLOSE CHK8.
           MOVE "pb324c.dat" TO WS-NAME.
           OPEN INPUT DYN8.
           READ DYN8.
           DISPLAY "READC=" DYN-REC.
           CLOSE DYN8.
           MOVE "pb324d.dat" TO WS-NAME.
           OPEN INPUT DYN8.
           READ DYN8.
           DISPLAY "READD=" DYN-REC.
           CLOSE DYN8.
           GOBACK.
END PROGRAM PB746A2.
*>--- test
*> id: pb324-assign-using-in-own-record
*> rules: [SR-12.4.5.2-7, GR-14.9.27.4-26]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:12.4.5.2 syntax rule 7, second half: data-name-1 "shall not be subordinate to the file
*> description entry for file-name-1." N2-NAME lives inside NF2's own record area, so every READ of NF2 would
*> overwrite the name the next OPEN of NF2 reads - the operand that selects the physical file would be file
*> content. COBOL1811 at every edition that has the USING phrase (2002 on, kb/Work PB746; kb/Work PB324).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB324N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NF2 ASSIGN USING N2-NAME
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  NF2.
       01  N2-REC.
           05  N2-NAME PIC X(10).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT NF2.
           CLOSE NF2.
           STOP RUN.
*>--- test
*> id: pb324-assign-using-not-alphanumeric
*> rules: [SR-12.4.5.2-7, GR-14.9.27.4-26]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:12.4.5.2 syntax rule 7, first half: "Data-name-1 shall reference an alphanumeric data item
*> and shall not be subordinate to the file description entry for file-name-1." §2023:9.1.21 states the same
*> requirement in the concepts - "The USING phrase references an alphanumeric data item whose content at the
*> time an OPEN, SORT, or MERGE statement for that file is executed uniquely identifies the specific physical
*> file to be accessed". WS-NUM is a category-NUMERIC item, so it cannot be data-name-1: COBOL1810 at every
*> edition that has the USING phrase (2002 on, kb/Work PB746), since the rule is the clause's own (kb/Work PB324).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB324N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NF1 ASSIGN USING WS-NUM
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  NF1.
       01  N1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC 9(5) VALUE 12345.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT NF1.
           CLOSE NF1.
           STOP RUN.
*>--- test
*> id: pb742-alternate-key-on-line-sequential-file
*> rules: [SR-12.4.5.2-8]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.2 SR8 sentence 1, over the OTHER Format-1 key clause and over the OTHER
*> sequential phrase. The ALTERNATE RECORD KEY clause is Format 1's alone (12.4.5.1), and LINE
*> SEQUENTIAL is a sequential organization (12.4.5.10.3 GR3), not an indexed one. The alternate
*> clause is screened per CLAUSE AS WRITTEN, so the rule fires on a clause whose data-name resolves
*> perfectly well - the violation is the clause's presence, not its operand.
*> ⚠ LINE SEQUENTIAL is a COBOL-2023 introduction as an ORGANIZATION phrase in this compiler, but
*> the file control entry is still rejected at every edition here because SR8 is what refuses it and
*> the below-2023 editions add their own introduction gate on top; the reject-at header names all
*> four because the case must be REFUSED at all four, whichever rule speaks first.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB742LSALT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN TO "pb742lsalt.dat"
        ORGANIZATION IS LINE SEQUENTIAL
        ALTERNATE RECORD KEY IS SQ-ALT.
DATA DIVISION.
FILE SECTION.
FD SQF.
01 SQ-REC.
   05 SQ-ALT PIC X(5).
   05 SQ-DATA PIC X(5).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT SQF
    CLOSE SQF
    STOP RUN.
*>--- test
*> id: pb742-collating-sequence-on-sequential-file
*> rules: [SR-12.4.5.2-8]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.2 SR8 sentence 1 over its THIRD operand - the collating-sequence-clause,
*> which 12.4.5.1 prints in Format 1 and in no other format. The rejection itself is not new
*> (COBOL1582 has always refused it); its CITATION was 12.4.5.7.1, the clause's descriptive
*> General paragraph, which states no obligation. SR8 is the sentence that does, and the message now
*> says so (kb/Work PB742, CLAUDE.md rule 1: a citation is validated, never inherited).
*> The traceability row SR-12.4.5.2-8 therefore names TWO code locations: the key-clause rows in
*> FileControlKeyRules, and this site - which reports where it does because the same test is also the
*> guard that stops the rest of the collating resolution.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB742SEQCOL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET ALPHA-X IS NATIVE.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN TO "pb742seqcol.dat"
        ORGANIZATION IS SEQUENTIAL
        COLLATING SEQUENCE IS ALPHA-X.
DATA DIVISION.
FILE SECTION.
FD SQF.
01 SQ-REC PIC X(10).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT SQF
    CLOSE SQF
    STOP RUN.
*>--- test
*> id: pb742-indexed-format-on-sort-merge-entry
*> rules: [SR-12.4.5.2-8]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.2 SR8 sentence 2 - "The associated file description entry shall not be a
*> sort-merge file description entry." The SECOND obligation of SR8, and the reason the rule is two
*> rows rather than one: sentence 1 speaks about the file's ORGANIZATION, and a sort-merge file has
*> none to speak of (12.4.5.1 Format 4 admits only the SEQUENTIAL phrase and no key clause at all).
*> Here the entry specifies Format 1 by writing a RECORD KEY clause while an SD describes the file.
*> COBOL1900, not COBOL0863: the subject is the file DESCRIPTION entry, not a key clause's own
*> rule, and the remedy is a different edit (describe the file with an FD, or drop the clause).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB742SDIX.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SRT ASSIGN TO "pb742sdix.tmp"
        RECORD KEY IS SR-KEY.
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
