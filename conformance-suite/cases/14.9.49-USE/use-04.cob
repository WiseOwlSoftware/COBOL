      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1_use_sr8_file_named_twice
      *> rules: [SR-14.9.49.3-8, 1985-SR-VII.4.6.3-3, 1985-SR-VIII.4.8.3-3, 1985-SR-XIII.4.8.3-3]
      *> accept: [85]
      *>---
      *> ISO §2023:14.9.49.3 SR8 - "The same file-name shall not appear in more than one USE AFTER
      *> EXCEPTION statement within the same procedure division." ONE statement is not more than
      *> one statement, so this program - whose single Format-1 USE writes F1 twice and then F2 -
      *> is LEGAL and shall compile. It is the ACCEPTING complement of that rule (its rejecting
      *> half is conformance-suite/cases/14.9.49-USE/l1-use-sr8-file-in-two-statements).
      *> The Format-1 figure (§2023:14.9.49.2, rendered from the printed page) writes the operand list
      *> as `{ file-name-1 } ...`: an ellipsis over a single brace group, with nothing restricting
      *> the repetition. §2023:14.9.49.4 GR6a then associates the one procedure with the file - "If
      *> file-name-1 is specified, the associated procedure is executed when the condition
      *> described in the USE statement occurs" - however many times the name is written, so the
      *> repetition changes no general rule either.
      *> Placed in the 85 corpus because SR8 is a FORMAT 1 rule and Format 1 exists at every
      *> edition: a green run at --std 85 proves the acceptance is not a 2023-only relaxation.
      *> The written-twice F1 must also bind ONCE, not twice - the declarative dispatch the
      *> emitter generates is a switch over the file, and two identical case labels would not
      *> compile - so a green run is itself the proof of the single binding.
      *>
      *> DERIVATION - every expected line follows from the rule text, nothing from the compiler.
      *>  * OPEN OUTPUT of an absent, non-optional file: §2023:14.9.27.4 GR4's table gives "Normal
      *>    open" for the OUTPUT row when the file is unavailable (it is created), and
      *>    §2023:9.1.13.2 GR1 gives the successful value - I-O status "00". WRITE and CLOSE of
      *>    that file likewise complete successfully, so both status items read 00 before the
      *>    reading pass begins.
      *>  * The first READ returns the one record just written: successful completion, I-O
      *>    status "00" (§2023:9.1.13.2 GR1), and the record area holds it.
      *>  * The second READ finds no next logical record: §2023:9.1.13.4 GR1a - "I-O status = 10.
      *>    A sequential READ statement is attempted and no next or prior logical record exists
      *>    in the physical file because ... the end of the physical file has been reached" -
      *>    which is also what §2023:14.9.30.4 GR24a sets: "The I-O status of the file connector
      *>    associated with file-name-1 is set to '10' to indicate the at end condition". No AT
      *>    END phrase is written, so §2023:14.9.49.4 GR6 selects the declarative, and GR6 a) is the
      *>    applicable arm for BOTH files: F1 because the statement names it (twice), F2 because
      *>    the same statement names it once.
      *>  * Control comes back after each handler: EC-I-O-AT-END is NON-fatal (§2023:14.6.13.1.6's
      *>    exception-name table marks it NF), so §2023:14.9.49.4 GR7b applies - "control is
      *>    returned to an implicit CONTINUE statement following the input-output statement whose
      *>    execution caused the exception". Hence the AFTER- lines are reached and HITS reaches 2.
      *>  * The status values the SECOND handler displays are ST1=00 ST2=10, not ST1=10: CLOSE F1
      *>    runs between the two readings and completes successfully, so §2023:9.1.13.2 GR1 has
      *>    already reset F1's status to 00 by then. Both items are displayed precisely because
      *>    that pair is what distinguishes the F2 invocation from a re-entry for F1.
      *>  * HITS=2 is the falsifiable part: were the repeated F1 to bind a second declarative
      *>    entry, or were the operand list to stop at the repetition and leave F2 unscoped, this
      *>    count and the DECL lines would differ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1USE8P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1use8p-1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "l1use8p-2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       FD F2.
       01 R2 PIC X(8).
       WORKING-STORAGE SECTION.
       01 ST1  PIC XX VALUE "??".
       01 ST2  PIC XX VALUE "??".
       01 HITS PIC 9  VALUE 0.
       01  HITS-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1 F1 F2.
       IO-PARA.
           ADD 1 TO HITS
           MOVE HITS TO HITS-E
           DISPLAY "DECL " HITS-E " ST1=" ST1 " ST2=" ST2.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           OPEN OUTPUT F1
           MOVE "REC-ONE " TO R1
           WRITE R1
           CLOSE F1
           OPEN OUTPUT F2
           MOVE "REC-TWO " TO R2
           WRITE R2
           CLOSE F2
           OPEN INPUT F1
           READ F1
           DISPLAY "R1=" R1 " ST1=" ST1
           READ F1
           DISPLAY "AFTER-F1 ST1=" ST1
           CLOSE F1
           OPEN INPUT F2
           READ F2
           DISPLAY "R2=" R2 " ST2=" ST2
           READ F2
           DISPLAY "AFTER-F2 ST2=" ST2
           CLOSE F2
           MOVE HITS TO HITS-E
           DISPLAY "HITS=" HITS-E
           EXIT PROGRAM.
       END PROGRAM L1USE8P.
      *>--- test
      *> id: pb5775-use-before-reporting-homonym
      *> rules: [SR-14.9.49.3-9, FMT-14.9.49.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5775. §2023:8.4.2.2.3 SR1 (cite.py: OK): "uniqueness shall be
      *> established through a sequence of qualifiers that precludes any
      *> ambiguity of reference". Working-Storage DA and report group DA are two
      *> declarations of one user-defined name, and USE BEFORE REPORTING DA
      *> names it unqualified: refused; DA OF R1 is the report entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5775F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "m4u.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 DA PIC X VALUE "W".
       REPORT SECTION.
       RD R-1.
       01 DA TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING DA.
       D1P.
           DISPLAY "BEFORE".
       END DECLARATIVES.
       M SECTION.
       P1.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DA OF R-1.
           TERMINATE R-1.
           CLOSE RPT.
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: pb365_report_group_qualified_85
      *> rules: [SR-14.9.49.3-9, GR-14.9.49.4-1, FMT-8.4.2.2.2, 1985-SR-IV.4.3.8.1-L2.4, 1985-SR-IV.4.3.8.1-L2.5, 1985-SR-VII.4.6.3-2, 1985-SR-VIII.4.8.3-2, 1985-SR-IX.4.8.3-2, 1985-SR-XIII.4.8.3-2, 1985-SR-XIII.4.9.3-5]
      *> accept: [85]
      *>---
      *> THE OLDEST EDITION'S ARM of the same rule its 2023 twin (2023/pb365_report_group_qualified) proves.
      *> §2023:8.4.2.2 qualification and §2023:14.9.16.3 SR1's "It may be qualified by a report-name" are edition-invariant
      *> — neither the uniqueness rule nor the report-group qualifier has an introduction edition — so the
      *> qualified spelling shall parse and bind identically at --std 85, and the declarative shall attach to the
      *> report its qualifier names.  There is NO gating diagnostic to check: nothing here is edition-gated.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT is the 2023 twin's, unchanged: the declarative names DET-A OF R-B, so
      *> only R-B's presentation runs it (§2023:14.9.49.4 GR8/GR9 c)-d)).  Expected: GEN-A, GEN-B, HOOK, N=1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB365RG85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RA ASSIGN TO "pb365-rg85-a.rpt".
           SELECT RB ASSIGN TO "pb365-rg85-b.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RA REPORT IS R-A.
       FD RB REPORT IS R-B.
       WORKING-STORAGE SECTION.
       01 WS-N   PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       REPORT SECTION.
       RD R-A PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "A=".
          02 COLUMN 3 PIC 9 SOURCE IS WS-N.
       RD R-B PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "B=".
          02 COLUMN 3 PIC 9 SOURCE IS WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR SECTION.
           USE BEFORE REPORTING DET-A OF R-B.
       BR-P.
           DISPLAY "HOOK".
           ADD 1 TO WS-N.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RA.
           OPEN OUTPUT RB.
           INITIATE R-A.
           INITIATE R-B.
           DISPLAY "GEN-A".
           GENERATE DET-A OF R-A.
           DISPLAY "GEN-B".
           GENERATE DET-A IN R-B.
           TERMINATE R-A.
           TERMINATE R-B.
           CLOSE RA.
           CLOSE RB.
           MOVE WS-N TO WS-N-E
           DISPLAY "N=" WS-N-E.
           EXIT PROGRAM.
       END PROGRAM PB365RG85.
