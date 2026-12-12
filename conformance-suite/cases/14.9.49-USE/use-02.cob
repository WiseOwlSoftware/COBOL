      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb370_use_file_beats_mode
      *> rules: [GR-14.9.49.4-5, 1985-GR-VIII.4.8.4-5]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.49.4 GR5: "Within a given procedure division, a USE
      *> statement specifying file-name-1 takes precedence over any USE
      *> statements specifying an INPUT, OUTPUT, I-O, or EXTEND phrase."
      *> GR3: "The first declarative that satisfies the selection
      *> criteria is executed and no other declaratives are executed",
      *> with a) (file-name-1 specified) examined before b) (not
      *> specified); and GR6 b) runs an INPUT procedure for a file
      *> opened in the input mode "except those files referenced by
      *> file-name-1 in another USE statement specifying the same
      *> condition". The two declaratives are written MODE FIRST, FILE
      *> SECOND, so a selection by source order would run the mode one;
      *> the rule's precedence is by tier, not by order.
      *>   F2  absent, opened INPUT, no file-scoped USE names it: the
      *>       INPUT procedure runs (the control - the mode arm is
      *>       live).
      *>   F1  absent, opened INPUT, named by the file-scoped USE: ONLY
      *>       the file procedure runs, although the INPUT one, written
      *>       first, also matches the mode.
      *> '35' is the §2023:9.1.13.6 GR5 value for OPEN INPUT of an absent
      *> non-optional file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB370UF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb370uf-absent-1.dat"
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "pb370uf-absent-2.dat"
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       FD F2.
       01 R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-MODE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D-MODE-P.
           DISPLAY "MODE-USE " ST1 " " ST2.
       D-FILE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D-FILE-P.
           DISPLAY "FILE-USE " ST1.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE "--" TO ST1
           OPEN INPUT F2
           DISPLAY "F2 " ST2
           OPEN INPUT F1
           DISPLAY "F1 " ST1
           EXIT PROGRAM.
       END PROGRAM PB370UF.
      *>--- test
      *> id: pb5821_use_global_input_excepts_named_file
      *> rules: [GR-14.9.49.4-5, GR-14.9.49.4-6]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5821. The containing program holds USE GLOBAL ... ON INPUT and,
      *>   in the same Procedure Division, USE ... ON FG (not GLOBAL).
      *>   §2023:14.9.49.4 GR6b applies the INPUT procedure to a file open or being
      *>   opened in the input mode "except those files referenced by file-name-1
      *>   in another USE statement specifying the same condition"; FG is such a
      *>   file. The contained program's failing OPEN INPUT FG therefore reaches no
      *>   qualifying declarative: the container's INPUT one is excepted, and the
      *>   one naming FG is not GLOBAL (§1985:X.5.5.4 GR1b).
      *> DERIVATION. FG is absent, so every OPEN INPUT answers '35' (§2023:9.1.13.6 GR5).
      *>   In the container the FG declarative runs (file-name scope), so its
      *>   line precedes "OUTER OPEN". The contained OPEN runs no declarative, so
      *>   "INNER OPEN 35" has no line before it. A compiler that runs the GLOBAL
      *>   INPUT declarative there prints OUTER-GLOBAL-INPUT 35 and fails the test.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5821NT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FG ASSIGN TO "pb5821-absent.rel"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  FG IS GLOBAL.
       01  FG-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX IS GLOBAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IN SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D1.
           DISPLAY "OUTER-GLOBAL-INPUT " FS.
       D-FG SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FG.
       D2.
           DISPLAY "OUTER-NAMED-LOCAL " FS.
       END DECLARATIVES.
       M SECTION.
       P.
           OPEN INPUT FG.
           DISPLAY "OUTER OPEN " FS.
           CALL "PB5821IN".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5821IN.
       PROCEDURE DIVISION.
       P2.
           OPEN INPUT FG.
           DISPLAY "INNER OPEN " FS.
           EXIT PROGRAM.
       END PROGRAM PB5821IN.
       END PROGRAM PB5821NT.
      *>--- test
      *> id: pb5200_use_mode_not_stale_after_failed_open
      *> rules: [GR-14.9.49.4-6]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5200 -- the open-mode USE procedures apply to a file "open in the <mode> mode or in the process of
      *> being opened in the <mode> mode" (§2023:14.9.49.4 GR6 b)-e); §1985:VII.4.6.4 GR5 b)-e)), and to no file
      *> after the OPEN that was attempting the mode has ended unsuccessfully.
      *> DERIVATION -- every expected line follows from the rules, nothing from the compiler:
      *>  - FI is a non-optional file no run of this test creates: an OPEN INPUT or OPEN EXTEND of it is unsuccessful
      *>    with I-O status 35 (§2023:9.1.13.6 GR5; §2023:14.9.27.4 GR4 Table 18). The corpus runner runs each program
      *>    in a fresh empty directory.
      *>  - OPEN INPUT: the file is being opened in the input mode, so the INPUT procedure runs once (§2023:14.9.49.4 GR6b, after the
      *>    status is set (§2023:14.9.27.4 GR25 a), b)): "USE INPUT 35", then the statement after the OPEN: "OPEN INPUT 35".
      *>  - OPEN EXTEND: likewise the EXTEND procedure (§2023:14.9.49.4 GR6e: "USE EXTEND 35", "OPEN EXTEND 35".
      *>  - READ, WRITE and CLOSE of a file that is NOT open are unsuccessful ('47', '48', '42': §2023:9.1.13.7
      *>    items 7, 8 and 2 -- READ of a file not open in the input or I-O mode, WRITE of one not open for output or
      *>    extend, CLOSE of one not in an open mode). The file is in no mode: not open, and no OPEN is executing. No open-mode procedure applies,
      *>    exactly as for the same statements before any OPEN, so none runs after the failed OPENs. A file-name USE
      *>    procedure is not declared, so each prints just its status line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5200A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FI ASSIGN TO "pb5200a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  FI.
       01  FR PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UI SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       UI-P.
           DISPLAY "USE INPUT " ST.
       UO SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       UO-P.
           DISPLAY "USE OUTPUT " ST.
       UE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON EXTEND.
       UE-P.
           DISPLAY "USE EXTEND " ST.
       UX SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON I-O.
       UX-P.
           DISPLAY "USE I-O " ST.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           READ FI.
           DISPLAY "READ BEFORE ANY OPEN " ST.
           OPEN INPUT FI.
           DISPLAY "OPEN INPUT " ST.
           READ FI.
           DISPLAY "READ AFTER FAILED OPEN " ST.
           MOVE "ABCD" TO FR.
           WRITE FR.
           DISPLAY "WRITE AFTER FAILED OPEN " ST.
           OPEN EXTEND FI.
           DISPLAY "OPEN EXTEND " ST.
           WRITE FR.
           DISPLAY "WRITE AFTER FAILED EXTEND " ST.
           CLOSE FI.
           DISPLAY "CLOSE AFTER FAILED OPEN " ST.
           EXIT PROGRAM.
       END PROGRAM PB5200A.
      *>--- test
      *> id: pb5200_use_mode_of_failed_implicit_open_sort_merge
      *> rules: [GR-14.9.49.4-6]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5200 -- the implicit OPEN of a SORT or MERGE USING file is an OPEN INPUT of that file, so when it
      *> fails the open-mode procedure of the INPUT mode runs: the file is "in the process of being opened in the
      *> input mode" (§2023:14.9.49.4 GR6b; §1985:VII.4.6.4 GR5b), and once the statement ends the file is in
      *> no mode, so a later READ of it is refused and applies no procedure.
      *> DERIVATION -- every expected line follows from the rules, nothing from the compiler:
      *>  - FJ is created empty (OPEN OUTPUT of an absent file succeeds, status 00, no procedure; CLOSE 00).
      *>  - SORT ... USING FI: FI is absent, so the implicit OPEN INPUT is unsuccessful with status 35
      *>    (§2023:14.9.27.4 Table 18, INPUT row); the INPUT procedure runs after the status is set: "USE INPUT 35".
      *>  - READ FI: FI is not open: status 47 (§2023:9.1.13.7), and no procedure applies: FI is in no mode.
      *>  - MERGE ... USING FI FJ: FI's implicit OPEN INPUT fails again (35), the INPUT procedure runs once;
      *>    FJ opens successfully, so the one line holds whichever order the files are opened in.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5200D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FI ASSIGN TO "pb5200d-in1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
           SELECT FJ ASSIGN TO "pb5200d-in2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SJ.
           SELECT FO ASSIGN TO "pb5200d-out.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "pb5200d-work".
       DATA DIVISION.
       FILE SECTION.
       FD  FI.
       01  IR PIC X(4).
       FD  FJ.
       01  JR PIC X(4).
       FD  FO.
       01  OR1 PIC X(4).
       SD  SW.
       01  SR PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       01  SJ PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UI SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       UI-P.
           DISPLAY "USE INPUT " ST.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT FJ.
           CLOSE FJ.
           SORT SW ON ASCENDING KEY SR USING FI GIVING FO.
           DISPLAY "AFTER SORT".
           READ FI AT END DISPLAY "AT END".
           DISPLAY "READ " ST.
           MERGE SW ON ASCENDING KEY SR USING FI FJ GIVING FO.
           DISPLAY "AFTER MERGE".
           EXIT PROGRAM.
       END PROGRAM PB5200D.
      *>--- test
      *> id: pb5200_use_mode_of_refused_open_41
      *> rules: [GR-14.9.49.4-6]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5200 -- an OPEN refused with I-O status 41 (the file connector is already open) is still an OPEN
      *> attempted in ITS mode, and the file is still open in the mode it was opened in: §2023:14.9.49.4 GR6 b)-e) apply
      *> a mode's procedure to a file "open in the <mode> mode or in the process of being opened in the <mode> mode"
      *> (§1985:VII.4.6.4 GR5 b)-e)), so both procedures qualify and the text orders neither. kb/Work PB5878 settles the
      *> order by CLAUDE.md rule 1 (GnuCOBOL's; docs/conformance determination D-USE-OPEN-MODE-BOTH): the procedure of the
      *> mode the file IS open in runs. pb5878_use_both_modes_open_mode_runs is the case of that order between two
      *> open modes; this one keeps every mode declared.
      *> DERIVATION -- every expected line follows from the rules and the determination, nothing from the compiler:
      *>  - OPEN OUTPUT of an absent file creates it (§2023:14.9.27.4 Table 18, OUTPUT row): status 00, no procedure.
      *>    WRITE 00, CLOSE 00. OPEN INPUT of the file now present: 00, no procedure.
      *>  - Each further OPEN names a file connector that is open: unsuccessful, status 41 (§2023:14.9.27.4 GR2,
      *>    §2023:9.1.13.7 GR1), the file unaffected and still open in the input mode (§2023:14.9.27.4 GR25). The
      *>    INPUT procedure, of the mode the file is open in, runs after the status is set, for each of the three.
      *>  - READ of the still-open input file is successful (status 00), no procedure; CLOSE 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5200B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FB ASSIGN TO "pb5200b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  FB.
       01  BR PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UI SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       UI-P.
           DISPLAY "USE INPUT " ST.
       UO SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       UO-P.
           DISPLAY "USE OUTPUT " ST.
       UE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON EXTEND.
       UE-P.
           DISPLAY "USE EXTEND " ST.
       UX SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON I-O.
       UX-P.
           DISPLAY "USE I-O " ST.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT FB.
           MOVE "ABCD" TO BR.
           WRITE BR.
           CLOSE FB.
           OPEN INPUT FB.
           DISPLAY "OPEN INPUT " ST.
           OPEN OUTPUT FB.
           DISPLAY "OPEN OUTPUT WHILE OPEN " ST.
           OPEN EXTEND FB.
           DISPLAY "OPEN EXTEND WHILE OPEN " ST.
           OPEN I-O FB.
           DISPLAY "OPEN I-O WHILE OPEN " ST.
           READ FB.
           DISPLAY "READ " ST.
           CLOSE FB.
           DISPLAY "CLOSE " ST.
           EXIT PROGRAM.
       END PROGRAM PB5200B.
      *>--- test
      *> id: pb5825_use_output_for_file_open_output
      *> rules: [GR-14.9.49.4-6]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5825. §2023:14.9.49.4 GR6c applies the OUTPUT procedure "for any
      *>   file open in the output mode or in the process of being opened in the
      *>   output mode"; GR6e does the same for the extend mode. A
      *>   file open OUTPUT is such a file when an OPEN INPUT of it fails '41'
      *>   (§2023:9.1.13.7 GR1), and with only OUTPUT and EXTEND procedures
      *>   declared nothing competes.
      *> DERIVATION. Each failing OPEN INPUT runs the procedure of the mode the
      *>   file is open in, before the DISPLAY that follows the statement: OUTPUT for
      *>   SF, EXTEND for GF. The OPEN OUTPUT of the open SF fails '41' too and
      *>   runs the OUTPUT procedure (the attempted mode).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5825MD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb5825sf.dat" FILE STATUS IS FS.
           SELECT GF ASSIGN TO "pb5825gf.dat" FILE STATUS IS FG.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SF-R PIC X(4).
       FD  GF.
       01  GF-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  FG PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-OUT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       U-OUT-P.
           DISPLAY "USE-OUTPUT SF=" FS.
       U-EXT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON EXTEND.
       U-EXT-P.
           DISPLAY "USE-EXTEND GF=" FG.
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT SF.
           DISPLAY "OPEN OUTPUT SF " FS.
           OPEN INPUT SF.
           DISPLAY "OPEN INPUT SF WHILE OPEN OUTPUT " FS.
           OPEN OUTPUT SF.
           DISPLAY "OPEN OUTPUT SF WHILE OPEN OUTPUT " FS.
           OPEN OUTPUT GF. CLOSE GF.
           OPEN EXTEND GF.
           DISPLAY "OPEN EXTEND GF " FG.
           OPEN INPUT GF.
           DISPLAY "OPEN INPUT GF WHILE OPEN EXTEND " FG.
           CLOSE SF GF.
           EXIT PROGRAM.
       END PROGRAM PB5825MD.
      *>--- test
      *> id: pb5878_use_both_modes_open_mode_runs
      *> rules: [GR-14.9.49.4-6]
      *> accept: [85, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5878. §2023:14.9.49.4 GR6c applies the OUTPUT procedure
      *>   "for any file open in the output mode or in the process of being
      *>   opened in the output mode"; GR6b and GR6e say the same of the
      *>   input and extend modes. An OPEN that fails '41' on a file open in
      *>   another mode (§2023:9.1.13.7 GR1) meets two of these sentences, and
      *>   the text orders neither. The order is the implementor's, and
      *>   WiseOwl takes GnuCOBOL's (CLAUDE.md rule 1; docs/conformance entry
      *>   D-USE-OPEN-MODE-BOTH): the procedure of the mode the file IS open
      *>   in runs. A compiler that runs the attempted mode's procedure, or
      *>   both, fails.
      *> DERIVATION. Each mode has a procedure. OPEN EXTEND of SF open
      *>   OUTPUT runs USE-OUTPUT; OPEN INPUT of SF open OUTPUT runs
      *>   USE-OUTPUT; OPEN OUTPUT of SF open EXTEND runs USE-EXTEND. Each
      *>   procedure runs before the DISPLAY that follows its statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5878SQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb5878sf.dat" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SF-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-INP SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       U-INP-P.
           DISPLAY "USE-INPUT " FS.
       U-OUT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       U-OUT-P.
           DISPLAY "USE-OUTPUT " FS.
       U-EXT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON EXTEND.
       U-EXT-P.
           DISPLAY "USE-EXTEND " FS.
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT SF.
           DISPLAY "OPEN OUTPUT " FS.
           OPEN EXTEND SF.
           DISPLAY "OPEN EXTEND WHILE OUTPUT " FS.
           OPEN INPUT SF.
           DISPLAY "OPEN INPUT WHILE OUTPUT " FS.
           CLOSE SF.
           OPEN EXTEND SF.
           DISPLAY "OPEN EXTEND " FS.
           OPEN OUTPUT SF.
           DISPLAY "OPEN OUTPUT WHILE EXTEND " FS.
           CLOSE SF.
           EXIT PROGRAM.
       END PROGRAM PB5878SQ.
      *>--- test
      *> id: pb344_use_mode_read_exception_85
      *> rules: [GR-14.9.49.4-6, DOC-A.1-218, 1985-GR-VII.4.6.4-5, 1985-GR-VIII.4.8.4-5, 1985-GR-IX.4.8.4-6, 1985-GR-XIII.4.8.4-6]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB344 — the ISO edition the compilation targets reaches the file connectors and the
      *> generated USE-declarative selector.  Until PB344 no edition reached either, so the 2023 rules
      *> were served to --std 85, 2002 and 2014 as well.
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  14.9.49.4 GR6 b)–e) — the open-mode-scoped declarative, "for any file open in the input mode or in
      *>    the process of being opened in the input mode" and its OUTPUT / I-O / EXTEND siblings.  (R1..R4)
      *>  9.1.13.1 — the I-O status is set before the declarative runs; '47' is a READ attempted on a file not
      *>    open in the input or I-O mode (R1), '10' the at end condition (R2), '46' a sequential READ with no
      *>    valid next record after an unsuccessful one (R3), '35' a failed OPEN INPUT of a file that is not
      *>    present and not optional (R4).
      *>  14.9.30.4 GR24 a) — the at end condition's '10'.                                             (R2)
      *>
      *> EDITIONS - R1..R4 ARE IDENTICAL AT 85, 2002, 2014 AND 2023, and that is the DETERMINATION this
      *> program pins (kb/Work PB344).  Annex E.2 item 19 b) reads "READ processing.  If an exception that is
      *> not an invalid key or at end occurs, any declarative that specifies INPUT or I-O would not have been
      *> executed.  It will now be executed", which read as a behaviour change would make R1 and R3
      *> edition-dependent.  It is not one.  Annex E is INFORMATIVE, E.1 scopes it to "a list of the
      *> substantive changes between the previous COBOL standard and this Working Draft International
      *> Standard" - ONE prior edition - and its own justification says the previous standard "was not clear
      *> or missing processing of some I-O exceptions", each sub-item adding "This appears to be an error in
      *> previous standards".  A silence is not a prohibition.  For the 1985 edition the behaviour is fixed
      *> the other way by that edition's own validation suite: NIST CCVS SQ122A/SQ136A/SQ137A/SQ138A require
      *> the INPUT declarative to run for a '46' READ and SQ148A the OUTPUT one for a '47' READ - SQ137A
      *> fails with the literal remark "INPUT DECLARATIVE NOT EXECUTED" against ANSI X3.23-1985 VII-2 1.3.5,
      *> VII-51 4.6.4(5).  GR6's open-mode tier is therefore edition-invariant and all four copies of this
      *> program expect the same lines.  VERSION_CHANGE_REFERENCE row 26.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB344R85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb344r85f.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-K
               FILE STATUS IS F-ST.
           SELECT H ASSIGN TO "pb344r85h.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS H-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC.
          05 F-K PIC X(4).
          05 F-V PIC X(6).
       FD H.
       01 H-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       01 H-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IN SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D-IN-P.
           DISPLAY "DECL-IN".
       D-OUT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       D-OUT-P.
           DISPLAY "DECL-OUT".
       END DECLARATIVES.
       MAIN SECTION.
       M-R1.
      *> R1 — a READ on a file open in the OUTPUT mode: '47', an exception that is neither at end nor
      *>      invalid key.
           OPEN OUTPUT F
           READ F NEXT RECORD END-READ
           DISPLAY "R1=" F-ST
           CLOSE F.
       M-R2.
      *> R2 — the AT END family with no AT END phrase written: the tier runs at EVERY edition.
           OPEN INPUT F
           READ F NEXT RECORD END-READ
           DISPLAY "R2=" F-ST.
       M-R3.
      *> R3 — a further sequential READ after the unsuccessful one: '46', again neither at end nor invalid key.
           READ F NEXT RECORD END-READ
           DISPLAY "R3=" F-ST
           CLOSE F.
       M-R4.
      *> R4 — a FAILED OPEN INPUT: not a READ, so the tier runs at every edition, through GR6 b)'s
      *>      "in the process of being opened in the input mode" half.
           OPEN INPUT H
           DISPLAY "R4=" H-ST
           EXIT PROGRAM.
       END PROGRAM PB344R85.
      *>--- test
      *> id: pb367_use_procedure_is_the_section_85
      *> rules: [GR-14.9.49.4-7, 1985-GR-VIII.4.8.4-6, 1985-GR-IX.4.8.4-6, 1985-GR-XIII.4.8.4-6]
      *> accept: [85]
      *>---
      *> kb/Work PB367 - a USE procedure is the whole remainder of its declarative section, at
      *> --std 85. The full derivation is in tests/conformance/2023/pb367_use_procedure_is_the_
      *> section.cob; this is the 85 WITNESS, because the rule is edition-INDEPENDENT: 14.9.49.3
      *> SR1, 14.4.2, 14.6.3 rule 1 and 14.9.14.4 GR1/GR2/GR7 carry the same text in every edition
      *> WiseOwl COBOL targets, and the truncation had no edition arm. Only USE format 1 is exercised
      *> here - the EXCEPTION CONDITION format and >>TURN are 2002-and-later, so this file gates
      *> clean at 85 while asserting the same rule.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>  . The second READ hits end-of-file with no AT END phrase => 9.1.13 I-O status 10, and
      *>    14.9.49.4 GR6 a) selects the file-name declarative D1.
      *>  . 14.9.49.3 SR1 makes the use procedure the REMAINDER OF THE SECTION and 14.4.2 ends that
      *>    section at END DECLARATIVES, so D1-P1, D1-EX, D1-P2 and D1-LAST all execute in the
      *>    14.6.3 statement-to-statement order => F1-A FS=10 / F1-B / F1-C.
      *>  . 14.9.14.4 GR1 - a format-1 EXIT "has no other effect", so D1-EX ends nothing.
      *>  . 14.9.14.4 GR2 - EXIT PROGRAM in a program that is not under a calling runtime element
      *>    "is treated as if it were a CONTINUE statement", so D1-LAST completes and control
      *>    reaches D1's return mechanism, which 14.9.14.4 GR7's NOTE places AFTER the section's
      *>    last paragraph.
      *>  . 14.9.49.4 GR7 b) - status 10 is not a fatal EC-I-O, so control returns to an implicit
      *>    CONTINUE following the READ => AFTER-READ FS=10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB367USE85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb367-use85.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS1 PIC XX VALUE "00".
       01 W-AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P1.
           DISPLAY "F1-A FS=" FS1.
       D1-EX.
           EXIT.
       D1-P2.
           DISPLAY "F1-B".
       D1-LAST.
           DISPLAY "F1-C".
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1.
           WRITE F1-REC FROM W-AAA.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1.
           READ F1.
           DISPLAY "AFTER-READ FS=" FS1.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM PB367USE85.
      *>--- test
      *> id: pb5127_detail_use_computes_source_before_rolled_addition
      *> rules: [GR-14.9.49.4-9, GR-13.18.54.4-7]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5127 review R1-1 - a detail's USE BEFORE REPORTING procedure that COMPUTES the detail's SOURCE
      *> operand runs BEFORE the detail's contribution is added into the control footing's SUM counter.
      *> §2023:14.9.49.4 GR9b (cite.py --check): the declarative is invoked "After incrementing sum counters defined
      *> in the report group"; the detail group defines no sum counter, so nothing it owes precedes the declarative.
      *> §2023:13.18.54.4 GR6: for a data-name-1 whose entry has a SOURCE clause "the value added is that of the
      *> operand of the SOURCE clause", read when the detail is processed, i.e. after its declarative computed it.
      *> Derivation: WS-IN 1, 2, 3; the declarative sets WS-X = 10, 20, 30; DE-AMT prints those; TOT = 10+20+30 = 60,
      *> which the USE of the footing reads at TERMINATE.  Adding before the declarative gave 0+10+20 = 30.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5127DETROLL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb5127detroll.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-IN   PIC 99 VALUE 0.
       01  WS-X    PIC 999 VALUE 0.
       01  WS-T    PIC 9999.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL.
       01  DE-1 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  DE-AMT COLUMN 1 PIC 999 SOURCE IS WS-X.
       01  CF-F TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           02  TOT COLUMN 1 PIC 9999 SUM DE-AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING DE-1.
       D1-P.
           COMPUTE WS-X = WS-IN * 10.
           DISPLAY "DETAIL " WS-X.
       D2 SECTION.
           USE BEFORE REPORTING CF-F.
       D2-P.
           MOVE TOT TO WS-T.
           DISPLAY "TOTAL " WS-T.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           MOVE 1 TO WS-IN GENERATE DE-1.
           MOVE 2 TO WS-IN GENERATE DE-1.
           MOVE 3 TO WS-IN GENERATE DE-1.
           TERMINATE R1.
           CLOSE RPT.
           GOBACK.
       END PROGRAM PB5127DETROLL.
      *>--- test
      *> id: pb5127_use_before_reporting_sees_crossfoot
      *> rules: [GR-14.9.49.4-9, GR-13.18.54.4-7]
      *> accept: [85]
      *>---
      *> kb/Work PB5127 - a control footing's USE BEFORE REPORTING procedure runs AFTER the footing's sum counters
      *> are crossfooted and rolled forward.
      *>
      *> §1985:XIII.3.20.4 GR10 (cite.py --check): a. "Sum counters are crossfooted, i.e., all sum counters defined in
      *> this report group that are operands of SUM clauses in the same report group are added to their sum
      *> counters." b. "Sum counters are rolled forward, i.e., all sum counters defined in the report group that are
      *> operands of SUM clauses in higher level control footing report groups are added to the higher level sum
      *> counters." c. "If there is a USE BEFORE REPORTING procedure that references the data-name of the report
      *> group the USE procedure is executed."  d./e. SUPPRESS skips the printing; f. the counters are reset.
      *> §2023:14.9.49.4 GR9b: the declarative is invoked "After incrementing sum counters defined in the report
      *> group".
      *>
      *> Derivation. CF-K (control WS-KEY) sums WS-AMT1 into SUB-A and WS-AMT2 into SUB-B and crossfoots both into
      *> CROSS; CF-F (FINAL) sums CROSS into GRAND, which is therefore rolled forward when CF-K is processed.
      *> Details: (key 1, 1, 10), (key 1, 2, 20), (key 2, 4, 40).  The second detail breaks nothing; the third
      *> breaks key 1.  The break processes CF-K for key 1 with SUB-A=3, SUB-B=30; step a gives CROSS=33, step b adds
      *> CROSS into GRAND, 33; only then does USE CF-K run, so it reads CROSS=  33 and GRAND=  33 (the bug read 0
      *> and 0).  Printing resets SUB-A, SUB-B and CROSS (f).  TERMINATE processes CF-K for key 2 (SUB-A=4, SUB-B=40,
      *> CROSS=44, GRAND=33+44=77) and then CF-F; the USE CF-K reads CROSS=  44 GRAND=  77.  The USE counts its own
      *> executions in WS-FTG and SUPPRESSes the second footing: SUPPRESS inhibits the printing only, so the counters
      *> still reset (f) and GRAND still rolled: USE CF-F reads GRAND=  77 and the last STATEMENT line, after the
      *> final resets, reads zero everywhere (LINE= 5: the suppressed footing printed no line, the FINAL footing one).
      *> Each USE line can fail: a USE run before step a or b reads the previous totals.
      *> Accepted at COBOL-85 only: a SUM whose addend is an entry of its own report group (the crossfoot of
      *> step a) is §2023:13.18.54.3 SR4b 's repeating-item case from 2002 (COBOL2730 otherwise); the order
      *> itself is every edition's (§2023:14.9.49.4 GR9b).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5127CFSEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rwcfseq.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9  VALUE 1.
       01  WS-AMT1 PIC 99 VALUE 0.
       01  WS-AMT2 PIC 99 VALUE 0.
       01  WS-FTG  PIC 9  VALUE 0.
       01  WS-D1   PIC 999.
       01  WS-D2   PIC 999.
       01  WS-D3   PIC 9999.
       01  WS-D4   PIC 9999.
       01  WS-LC   PIC 99.
       01  WS-D1-E PIC ZZ9.
       01  WS-D2-E PIC ZZ9.
       01  WS-D3-E PIC ZZZ9.
       01  WS-D4-E PIC ZZZ9.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL WS-KEY.
       01  DE-1 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN NUMBER IS 1 PIC 99 SOURCE IS WS-AMT1.
           02  COLUMN NUMBER IS 4 PIC 99 SOURCE IS WS-AMT2.
       01  CF-K TYPE IS CONTROL FOOTING WS-KEY LINE NUMBER IS PLUS 1.
           02  SUB-A COLUMN NUMBER IS 1 PIC 999 SUM WS-AMT1.
           02  SUB-B COLUMN NUMBER IS 5 PIC 999 SUM WS-AMT2.
           02  CROSS COLUMN NUMBER IS 9 PIC 9999 SUM SUB-A SUB-B.
       01  CF-F TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           02  GRAND COLUMN NUMBER IS 1 PIC 9999 SUM CROSS.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING CF-K.
       D1-P.
           MOVE SUB-A TO WS-D1.
           MOVE SUB-B TO WS-D2.
           MOVE CROSS TO WS-D3.
           MOVE GRAND TO WS-D4.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-D1 TO WS-D1-E
           MOVE WS-D2 TO WS-D2-E
           MOVE WS-D3 TO WS-D3-E
           MOVE WS-D4 TO WS-D4-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "USE CF-K  A=" WS-D1-E " B=" WS-D2-E " CROSS="
               WS-D3-E
               " GRAND=" WS-D4-E " LINE=" WS-LC-E.
           ADD 1 TO WS-FTG.
           IF WS-FTG = 2
               SUPPRESS PRINTING.
       D2 SECTION.
           USE BEFORE REPORTING CF-F.
       D2-P.
           MOVE SUB-A TO WS-D1.
           MOVE SUB-B TO WS-D2.
           MOVE CROSS TO WS-D3.
           MOVE GRAND TO WS-D4.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-D1 TO WS-D1-E
           MOVE WS-D2 TO WS-D2-E
           MOVE WS-D3 TO WS-D3-E
           MOVE WS-D4 TO WS-D4-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "USE CF-F  A=" WS-D1-E " B=" WS-D2-E " CROSS="
               WS-D3-E
               " GRAND=" WS-D4-E " LINE=" WS-LC-E.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           MOVE 1 TO WS-KEY MOVE 1 TO WS-AMT1 MOVE 10 TO WS-AMT2.
           GENERATE DE-1.
           PERFORM SHOW-P.
           MOVE 1 TO WS-KEY MOVE 2 TO WS-AMT1 MOVE 20 TO WS-AMT2.
           GENERATE DE-1.
           PERFORM SHOW-P.
           MOVE 2 TO WS-KEY MOVE 4 TO WS-AMT1 MOVE 40 TO WS-AMT2.
           GENERATE DE-1.
           PERFORM SHOW-P.
           TERMINATE R1.
           PERFORM SHOW-P.
           CLOSE RPT.
           EXIT PROGRAM.
       SHOW-P.
           MOVE SUB-A TO WS-D1.
           MOVE SUB-B TO WS-D2.
           MOVE CROSS TO WS-D3.
           MOVE GRAND TO WS-D4.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-D1 TO WS-D1-E
           MOVE WS-D2 TO WS-D2-E
           MOVE WS-D3 TO WS-D3-E
           MOVE WS-D4 TO WS-D4-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "STATEMENT A=" WS-D1-E " B=" WS-D2-E " CROSS="
               WS-D3-E
               " GRAND=" WS-D4-E " LINE=" WS-LC-E.
       END PROGRAM PB5127CFSEQ.
      *>--- test
      *> id: pb361-use-outside-declaratives
      *> rules: [SR-14.9.49.3-1]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.49.3 SR1: "A USE statement, when present, shall immediately follow a section header in
      *> the declaratives portion of the procedure division and shall appear in a sentence by itself." This
      *> program has no DECLARATIVES; its USE statement is in an ordinary paragraph (kb/Work PB361). It used
      *> to compile clean and abort the run unit as a "not implemented" feature when reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB361UOD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb361uod.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       M1.
           DISPLAY "M1".
           STOP RUN.
       M2.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
