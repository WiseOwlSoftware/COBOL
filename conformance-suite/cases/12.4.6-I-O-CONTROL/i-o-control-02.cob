      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4945-rerun-records-without-on
      *> rules: [FMT-12.4.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4945 - the X3.23-1985 RERUN clause (§1985:VII.2.12).
      *> FS, FT and FU are sequential (FT by default, the ORGANIZATION
      *> clause omitted), FR is relative and FI indexed; SW1-ON is a
      *> switch status of SPECIAL-NAMES. The clause was parsed and
      *> ignored, so the violation below compiled clean at 85.
      *> SR3: "When either the integer-1 RECORDS phrase or the integer-2
      *> CLOCK-UNITS phrase is specified, implementor-name-1 must be
      *> given in the RERUN clause." This clause has no ON phrase.
      *> Expected: COBOL6530 at every edition (from 2002 the clause is
      *> also COBOL0902, removed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4945R3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "P4945R3S" ORGANIZATION IS SEQUENTIAL.
           SELECT FT ASSIGN TO "P4945R3T".
           SELECT FU ASSIGN TO "P4945R3U" ORGANIZATION SEQUENTIAL.
           SELECT FR ASSIGN TO "P4945R3R" ORGANIZATION IS RELATIVE.
           SELECT FI ASSIGN TO "P4945R3I" ORGANIZATION IS INDEXED
               RECORD KEY IS KI.
       I-O-CONTROL.
           RERUN EVERY 100 RECORDS OF FS.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 RS PIC X(10).
       FD FT.
       01 RT PIC X(10).
       FD FU.
       01 RU PIC X(10).
       FD FR.
       01 RR PIC X(10).
       FD FI.
       01 RI.
           02 KI PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "P4945R3".
           STOP RUN.
      *>--- test
      *> id: pb4945-rerun-reel-same-file-twice
      *> rules: [FMT-12.4.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4945 - the X3.23-1985 RERUN clause (§1985:VII.2.12).
      *> FS, FT and FU are sequential (FT by default, the ORGANIZATION
      *> clause omitted), FR is relative and FI indexed; SW1-ON is a
      *> switch status of SPECIAL-NAMES. The clause was parsed and
      *> ignored, so the violation below compiled clean at 85.
      *> SR4 b: "When multiple END OF REEL or END OF UNIT phrases are
      *> specified, no two of them may specify the same file-name-2."
      *> Expected: COBOL6531 at every edition (from 2002 the clause is
      *> also COBOL0902, removed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4945R7.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "P4945R7S" ORGANIZATION IS SEQUENTIAL.
           SELECT FT ASSIGN TO "P4945R7T".
           SELECT FU ASSIGN TO "P4945R7U" ORGANIZATION SEQUENTIAL.
           SELECT FR ASSIGN TO "P4945R7R" ORGANIZATION IS RELATIVE.
           SELECT FI ASSIGN TO "P4945R7I" ORGANIZATION IS INDEXED
               RECORD KEY IS KI.
       I-O-CONTROL.
           RERUN EVERY END OF REEL OF FS
           RERUN ON SYSRR EVERY END OF UNIT OF FS.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 RS PIC X(10).
       FD FT.
       01 RT PIC X(10).
       FD FU.
       01 RU PIC X(10).
       FD FR.
       01 RR PIC X(10).
       FD FI.
       01 RI.
           02 KI PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "P4945R7".
           STOP RUN.
      *>--- test
      *> id: pb4945-rerun-undefined-file
      *> rules: [FMT-12.4.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4945 - the X3.23-1985 RERUN clause (§1985:VII.2.12).
      *> FS, FT and FU are sequential (FT by default, the ORGANIZATION
      *> clause omitted), FR is relative and FI indexed; SW1-ON is a
      *> switch status of SPECIAL-NAMES. The clause was parsed and
      *> ignored, so the violation below compiled clean at 85.
      *> File-name-2 is a reference to a file, and NOSUCH names none
      *> (§1985:IV.4.3.8: "a statement in a COBOL program must contain a
      *> reference which uniquely identifies that resource").
      *> Expected: COBOL1639 at every edition (from 2002 the clause is
      *> also COBOL0902, removed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4945R9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "P4945R9S" ORGANIZATION IS SEQUENTIAL.
           SELECT FT ASSIGN TO "P4945R9T".
           SELECT FU ASSIGN TO "P4945R9U" ORGANIZATION SEQUENTIAL.
           SELECT FR ASSIGN TO "P4945R9R" ORGANIZATION IS RELATIVE.
           SELECT FI ASSIGN TO "P4945R9I" ORGANIZATION IS INDEXED
               RECORD KEY IS KI.
       I-O-CONTROL.
           RERUN ON SYSRR EVERY 100 RECORDS OF NOSUCH.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 RS PIC X(10).
       FD FT.
       01 RT PIC X(10).
       FD FU.
       01 RU PIC X(10).
       FD FR.
       01 RR PIC X(10).
       FD FI.
       01 RI.
           02 KI PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "P4945R9".
           STOP RUN.
      *>--- test
      *> id: pb4945_rerun_seven_forms_85
      *> rules: [FMT-12.4.6.2]
      *> accept: [85]
      *>---
      *> kb/Work PB4945 - the seven forms of the X3.23-1985 RERUN clause
      *> (§1985:VII.2.12.4 GR2 a-g), each written once, and every
      *> syntax rule of §1985:VII.2.12.3 respected:
      *>   SR1 - file-name-1 (FT) is sequential (by default).
      *>   SR2 - every END OF REEL/UNIT file-name-2 is sequential.
      *>   SR3 - RECORDS and CLOCK-UNITS name implementor-name-1 SYSRR.
      *>   SR4 - no file-name-2 twice among the RECORDS phrases, nor
      *>         among the END OF REEL/UNIT phrases; FS is in one of
      *>         each, which SR4 permits.
      *>   SR5 - one CLOCK-UNITS phrase.
      *> The RECORDS phrase's file-name-2 may have "any organization or
      *> access" (GR2 d), so FI, an indexed file, is legal there. Of
      *> the seven forms only integer-1 RECORDS writes rerun
      *> information (kb/Work PB5198; its own test is pb5198_rerun_
      *> records_device_85), so the clause has no program-visible
      *> effect on stdout.
      *> FS, FT and FU are sequential, FR relative, FI indexed.
      *> Expected: the program compiles at 85 and displays its name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4945RA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "P4945RAS" ORGANIZATION IS SEQUENTIAL.
           SELECT FT ASSIGN TO "P4945RAT".
           SELECT FU ASSIGN TO "P4945RAU" ORGANIZATION SEQUENTIAL.
           SELECT FR ASSIGN TO "P4945RAR" ORGANIZATION IS RELATIVE.
           SELECT FI ASSIGN TO "P4945RAI" ORGANIZATION IS INDEXED
               RECORD KEY IS KI.
       I-O-CONTROL.
           RERUN EVERY END OF REEL OF FS
           RERUN ON FT EVERY END OF UNIT OF FT
           RERUN ON SYSRR EVERY END OF UNIT OF FU
           RERUN ON SYSRR EVERY 100 RECORDS OF FS
           RERUN ON SYSRR EVERY 100 RECORDS OF FI
           RERUN ON SYSRR EVERY 5 CLOCK-UNITS
           RERUN ON SYSRR EVERY SW1-ON
           RERUN ON FT EVERY SW1-ON.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 RS PIC X(10).
       FD FT.
       01 RT PIC X(10).
       FD FU.
       01 RU PIC X(10).
       FD FR.
       01 RR PIC X(10).
       FD FI.
       01 RI.
           02 KI PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "P4945RA".
           EXIT PROGRAM.
       END PROGRAM P4945RA.
      *>--- test
      *> id: pb829-io-control-unrecognized-clause
      *> rules: [FMT-12.4.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB829 - the CLOSED ISO 12.4.6.2 general format.  ONE grammar rule -
      *> `genericClause : IDENTIFIER (IDENTIFIER|literal)*`, described in the grammar as a
      *> "vendor/extension hook" - was wired into SIX sites spanning EIGHT closed general formats, and
      *> every one of them swallowed any word run the format does not define, at every edition and every
      *> strictness, with no diagnostic anywhere.  This program compiled CLEAN and RAN, with WIBBLE simply
      *> discarded.  ISO 4.2.2 makes a general format the definition of what may be written ("An
      *> implementation shall provide a warning mechanism ... to indicate violations of the general formats
      *> and the explicit syntax rules of standard COBOL"), so the word is now NAMED: COBOL1970.
      *> The 12.4.6.2 clause list was RENDERED from the printed page (PDF p363 / folio 333) before it was
      *> closed - closing a list against the lossy OCR diagram would REJECT LEGAL SOURCE, which is strictly
      *> worse than the silence it replaces.
      *> Rejected at 85 as well as 2023: the general format is a closed list in every edition of the
      *> standard, and neither WIBBLE nor WOBBLE is a reserved word at any of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB829IO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb829io.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           WIBBLE WOBBLE.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01 FREC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
