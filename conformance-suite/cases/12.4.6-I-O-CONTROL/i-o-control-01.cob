      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb2727-io-control-period-missing
      *> rules: [FMT-12.4.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB2727 - ISO 12.4.6.2 closes the I-O-CONTROL paragraph's run of SAME clauses with a
      *> separator period (5.2.1).  A paragraph with no period at all before the DATA DIVISION header
      *> compiled clean at every edition; it is refused by name at its last clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N2727IM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "N2727IM1.dat".
           SELECT F2 ASSIGN TO "N2727IM2.dat".
       I-O-CONTROL.
           SAME AREA FOR F1 F2
           DATA DIVISION.
       FILE SECTION.
           FD F1. 01 R1 PIC X(4).
           FD F2. 01 R2 PIC X(4).
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: pb2727-io-control-period-per-clause
      *> rules: [FMT-12.4.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB2727 - ISO 12.4.6.2 prints the I-O-CONTROL paragraph's run of SAME clauses as ONE
      *> sentence closed by one separator period (only the APPLY COMMIT clause is a sentence of its
      *> own), and 5.2.1 binds the punctuation a general format prints.  A period after each SAME
      *> clause compiled clean at every edition; it is refused by name at the inner period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N2727IP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "N2727IP1.dat".
           SELECT F2 ASSIGN TO "N2727IP2.dat".
           SELECT F3 ASSIGN TO "N2727IP3.dat".
           SELECT F4 ASSIGN TO "N2727IP4.dat".
       I-O-CONTROL.
           SAME AREA FOR F1 F2.
           SAME RECORD AREA FOR F3 F4.
       DATA DIVISION.
       FILE SECTION.
       FD F1. 01 R1 PIC X(4).
       FD F2. 01 R2 PIC X(4).
       FD F3. 01 R3 PIC X(4).
       FD F4. 01 R4 PIC X(4).
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: pb4919-rerun-records-without-file
      *> rules: [FMT-12.4.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4919 - the X3.23-1985 RERUN clause's integer-1
      *> RECORDS phrase without file-name-2. The printed general format
      *> (§1985:VII.2.12.2, page VII-17) closes one brace pair over
      *> [END OF] {REEL | UNIT} and integer-1 RECORDS and follows it with
      *> OF file-name-2, outside brackets: the records counted are
      *> file-name-2's, so file-name-2 is required. The grammar had
      *> transcribed the arm as integer-1 RECORDS [OF file-name-2] and
      *> compiled this clause clean at 85.
      *> Expected: COBOL6496 at every edition (from 2002 the clause is
      *> also COBOL0902, removed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4919RN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "P4919RN".
       I-O-CONTROL.
           RERUN ON SYSRR EVERY 100 RECORDS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "P4919RN".
           STOP RUN.
      *>--- test
      *> id: pb4919_rerun_optional_words_85
      *> rules: [FMT-12.4.6.2]
      *> accept: [85]
      *>---
      *> kb/Work PB4919 - the X3.23-1985 RERUN clause's optional words.
      *> The printed general format (§1985:VII.2.12.2, page VII-17):
      *>   RERUN [ON {file-name-1 | implementor-name-1}]
      *>     EVERY {{[END OF] {REEL | UNIT} | integer-1 RECORDS}
      *>              OF file-name-2
      *>           | integer-2 CLOCK-UNITS | condition-name-1}
      *> underlines RERUN, ON, END, REEL, UNIT, RECORDS and CLOCK-UNITS
      *> only, so EVERY and both OFs are optional words. The grammar
      *> demanded EVERY, the OF after REEL/UNIT and the OF of END OF:
      *> each leg below omits one or more of them and was COBOL5506.
      *> The Relative and Indexed I-O modules print a subset and point
      *> here (§1985:VIII.2.6.3 GR1). The legs respect the clause's
      *> syntax rules: RECORDS names an implementor-name in ON (SR3),
      *> no file-name-2 repeats within RECORDS or END OF REEL/UNIT
      *> (SR4), and file-name-1 is a sequential file (SR1). Only the
      *> RECORDS form writes rerun information (kb/Work PB5198), onto
      *> SYSRR, so the clause has no effect on stdout.
      *> Expected: the program compiles at 85 and displays its name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4919RR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "P4919R1".
           SELECT F2 ASSIGN TO "P4919R2".
       I-O-CONTROL.
           RERUN ON SYSRR 100 RECORDS F1
           RERUN ON SYSRR EVERY 200 RECORDS OF F2
           RERUN ON F1 EVERY END REEL F2
           RERUN END OF UNIT OF F1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       FD F2.
       01 R2 PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "P4919RR".
           EXIT PROGRAM.
       END PROGRAM P4919RR.
      *>--- test
      *> id: pb4945-multiple-file-undefined-file
      *> rules: [FMT-12.4.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4945 sibling sweep - the X3.23-1985 MULTIPLE FILE
      *> TAPE
      *> clause (§1985:VII.2.11). The clause was parsed and ignored, so
      *> the undefined file-name below compiled clean at 85.
      *> The sibling clause: the MULTIPLE FILE TAPE clause's file-names
      *> are references to the files "used in the object program"
      *> (§1985:VII.2.11.3 GR1), and NOSUCH names none (§1985:IV.4.3.8).
      *> Expected: COBOL1639 at every edition (from 2002 the clause is
      *> also COBOL0902, removed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4945RC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "P4945RCS" ORGANIZATION IS SEQUENTIAL.
           SELECT FT ASSIGN TO "P4945RCT".
           SELECT FU ASSIGN TO "P4945RCU" ORGANIZATION SEQUENTIAL.
           SELECT FR ASSIGN TO "P4945RCR" ORGANIZATION IS RELATIVE.
           SELECT FI ASSIGN TO "P4945RCI" ORGANIZATION IS INDEXED
               RECORD KEY IS KI.
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS NOSUCH FS.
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
           DISPLAY "P4945RC".
           STOP RUN.
      *>--- test
      *> id: pb4945-rerun-clock-units-on-file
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
      *> given in the RERUN clause." The ON phrase names file-name-1
      *> FS, not an implementor-name.
      *> Expected: COBOL6530 at every edition (from 2002 the clause is
      *> also COBOL0902, removed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4945R4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "P4945R4S" ORGANIZATION IS SEQUENTIAL.
           SELECT FT ASSIGN TO "P4945R4T".
           SELECT FU ASSIGN TO "P4945R4U" ORGANIZATION SEQUENTIAL.
           SELECT FR ASSIGN TO "P4945R4R" ORGANIZATION IS RELATIVE.
           SELECT FI ASSIGN TO "P4945R4I" ORGANIZATION IS INDEXED
               RECORD KEY IS KI.
       I-O-CONTROL.
           RERUN ON FS EVERY 10 CLOCK-UNITS.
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
           DISPLAY "P4945R4".
           STOP RUN.
      *>--- test
      *> id: pb4945-rerun-clock-units-twice
      *> rules: [FMT-12.4.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4945 - the X3.23-1985 RERUN clause (§1985:VII.2.12).
      *> FS, FT and FU are sequential (FT by default, the ORGANIZATION
      *> clause omitted), FR is relative and FI indexed; SW1-ON is a
      *> switch status of SPECIAL-NAMES. The clause was parsed and
      *> ignored, so the violation below compiled clean at 85.
      *> SR5: "Only one RERUN clause containing the CLOCK-UNITS phrase
      *> may be specified."
      *> Expected: COBOL6531 at every edition (from 2002 the clause is
      *> also COBOL0902, removed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4945R8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "P4945R8S" ORGANIZATION IS SEQUENTIAL.
           SELECT FT ASSIGN TO "P4945R8T".
           SELECT FU ASSIGN TO "P4945R8U" ORGANIZATION SEQUENTIAL.
           SELECT FR ASSIGN TO "P4945R8R" ORGANIZATION IS RELATIVE.
           SELECT FI ASSIGN TO "P4945R8I" ORGANIZATION IS INDEXED
               RECORD KEY IS KI.
       I-O-CONTROL.
           RERUN ON SYSRR EVERY 10 CLOCK-UNITS
           RERUN ON SYSRR EVERY 20 CLOCK-UNITS.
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
           DISPLAY "P4945R8".
           STOP RUN.
      *>--- test
      *> id: pb4945-rerun-condition-not-a-switch
      *> rules: [FMT-12.4.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4945 - the X3.23-1985 RERUN clause (§1985:VII.2.12).
      *> FS, FT and FU are sequential (FT by default, the ORGANIZATION
      *> clause omitted), FR is relative and FI indexed; SW1-ON is a
      *> switch status of SPECIAL-NAMES. The clause was parsed and
      *> ignored, so the violation below compiled clean at 85.
      *> Condition-name-1 is a status of a switch "defined in the
      *> SPECIAL-NAMES paragraph" (GR2 f, g); NOTACOND is declared
      *> nowhere.
      *> Expected: COBOL1639 at every edition (from 2002 the clause is
      *> also COBOL0902, removed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4945RB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "P4945RBS" ORGANIZATION IS SEQUENTIAL.
           SELECT FT ASSIGN TO "P4945RBT".
           SELECT FU ASSIGN TO "P4945RBU" ORGANIZATION SEQUENTIAL.
           SELECT FR ASSIGN TO "P4945RBR" ORGANIZATION IS RELATIVE.
           SELECT FI ASSIGN TO "P4945RBI" ORGANIZATION IS INDEXED
               RECORD KEY IS KI.
       I-O-CONTROL.
           RERUN ON SYSRR EVERY NOTACOND.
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
           DISPLAY "P4945RB".
           STOP RUN.
      *>--- test
      *> id: pb4945-rerun-condition-without-on
      *> rules: [FMT-12.4.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4945 - the X3.23-1985 RERUN clause (§1985:VII.2.12).
      *> FS, FT and FU are sequential (FT by default, the ORGANIZATION
      *> clause omitted), FR is relative and FI indexed; SW1-ON is a
      *> switch status of SPECIAL-NAMES. The clause was parsed and
      *> ignored, so the violation below compiled clean at 85.
      *> GR2 lists the seven forms of the clause; the two that write
      *> condition-name-1 (f and g) both specify the ON phrase, naming
      *> implementor-name-1 or file-name-1, so condition-name-1 with no
      *> ON
      *> phrase is no form of the clause.
      *> Expected: COBOL6530 at every edition (from 2002 the clause is
      *> also COBOL0902, removed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4945R5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "P4945R5S" ORGANIZATION IS SEQUENTIAL.
           SELECT FT ASSIGN TO "P4945R5T".
           SELECT FU ASSIGN TO "P4945R5U" ORGANIZATION SEQUENTIAL.
           SELECT FR ASSIGN TO "P4945R5R" ORGANIZATION IS RELATIVE.
           SELECT FI ASSIGN TO "P4945R5I" ORGANIZATION IS INDEXED
               RECORD KEY IS KI.
       I-O-CONTROL.
           RERUN EVERY SW1-ON.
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
           DISPLAY "P4945R5".
           STOP RUN.
      *>--- test
      *> id: pb4945-rerun-end-of-unit-of-indexed-file
      *> rules: [FMT-12.4.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4945 - the X3.23-1985 RERUN clause (§1985:VII.2.12).
      *> FS, FT and FU are sequential (FT by default, the ORGANIZATION
      *> clause omitted), FR is relative and FI indexed; SW1-ON is a
      *> switch status of SPECIAL-NAMES. The clause was parsed and
      *> ignored, so the violation below compiled clean at 85.
      *> SR2: "The END OF REEL/UNIT phrase may only be used if
      *> file-name-2 is a sequentially organized file." FI is indexed.
      *> Expected: COBOL6529 at every edition (from 2002 the clause is
      *> also COBOL0902, removed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4945R2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "P4945R2S" ORGANIZATION IS SEQUENTIAL.
           SELECT FT ASSIGN TO "P4945R2T".
           SELECT FU ASSIGN TO "P4945R2U" ORGANIZATION SEQUENTIAL.
           SELECT FR ASSIGN TO "P4945R2R" ORGANIZATION IS RELATIVE.
           SELECT FI ASSIGN TO "P4945R2I" ORGANIZATION IS INDEXED
               RECORD KEY IS KI.
       I-O-CONTROL.
           RERUN ON SYSRR EVERY END OF UNIT OF FI.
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
           DISPLAY "P4945R2".
           STOP RUN.
      *>--- test
      *> id: pb4945-rerun-on-relative-file
      *> rules: [FMT-12.4.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4945 - the X3.23-1985 RERUN clause (§1985:VII.2.12).
      *> FS, FT and FU are sequential (FT by default, the ORGANIZATION
      *> clause omitted), FR is relative and FI indexed; SW1-ON is a
      *> switch status of SPECIAL-NAMES. The clause was parsed and
      *> ignored, so the violation below compiled clean at 85.
      *> SR1: "File-name-1 must be a sequentially organized file."
      *> FR, named in the ON phrase, is relative.
      *> Expected: COBOL6529 at every edition (from 2002 the clause is
      *> also COBOL0902, removed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4945R1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "P4945R1S" ORGANIZATION IS SEQUENTIAL.
           SELECT FT ASSIGN TO "P4945R1T".
           SELECT FU ASSIGN TO "P4945R1U" ORGANIZATION SEQUENTIAL.
           SELECT FR ASSIGN TO "P4945R1R" ORGANIZATION IS RELATIVE.
           SELECT FI ASSIGN TO "P4945R1I" ORGANIZATION IS INDEXED
               RECORD KEY IS KI.
       I-O-CONTROL.
           RERUN ON FR EVERY END OF REEL OF FS.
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
           DISPLAY "P4945R1".
           STOP RUN.
      *>--- test
      *> id: pb4945-rerun-records-same-file-twice
      *> rules: [FMT-12.4.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4945 - the X3.23-1985 RERUN clause (§1985:VII.2.12).
      *> FS, FT and FU are sequential (FT by default, the ORGANIZATION
      *> clause omitted), FR is relative and FI indexed; SW1-ON is a
      *> switch status of SPECIAL-NAMES. The clause was parsed and
      *> ignored, so the violation below compiled clean at 85.
      *> SR4 a: "When multiple integer-1 RECORDS phrases are specified,
      *> no two of them may specify the same file-name-2."
      *> Expected: COBOL6531 at every edition (from 2002 the clause is
      *> also COBOL0902, removed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4945R6.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "P4945R6S" ORGANIZATION IS SEQUENTIAL.
           SELECT FT ASSIGN TO "P4945R6T".
           SELECT FU ASSIGN TO "P4945R6U" ORGANIZATION SEQUENTIAL.
           SELECT FR ASSIGN TO "P4945R6R" ORGANIZATION IS RELATIVE.
           SELECT FI ASSIGN TO "P4945R6I" ORGANIZATION IS INDEXED
               RECORD KEY IS KI.
       I-O-CONTROL.
           RERUN ON SYSRR EVERY 100 RECORDS OF FS
           RERUN ON SYSRR EVERY 200 RECORDS OF FS.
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
           DISPLAY "P4945R6".
           STOP RUN.
