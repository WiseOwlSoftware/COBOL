      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5007-default-clause-below-2002
      *> rules: [FMT-13.16.2, FMT-13.18.17.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5007 - the DEFAULT clause (ISO 13.18.17) is one of
      *> the 13.16.2 validation-clauses, the VALIDATE facility's data
      *> description syntax: a COBOL-2002 introduction. 8.9 reserves
      *> DEFAULT from 2002, and COBOL-85 has no such clause. At --std 85
      *> the entry is therefore refused BY NAME, the edition diagnostic
      *> COBOL0900 naming its introduction, as the VALIDATE statement is
      *> (cases/14.9.50-VALIDATE/pb3148-validate-statement-below-2002),
      *> with no COBOL1708 decline beside it: the facility is not
      *> COBOL-85's to decline. It drew a generic COBOL5506 at the
      *> literal ("expected EXTERNAL or GLOBAL") when the clause's
      *> grammar arm asked the edition. A COBOL-85 program that names an
      *> item DEFAULT keeps it (the reservation gate). The refusal at
      *> 2002 and later is
      *> wiseowl/cases/13.18.17-DEFAULT/declined-validate-default.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5007DF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC PIC X(4) DEFAULT IS "AB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5577-default-clause-twice
      *> rules: [FMT-13.18.17.2]
      *> portable: unverified
      *>---
      *> The validation-clauses sub-figure of ISO §2023:13.16.2 (ISO/IEC
      *> 1989:2002 §13.14.1) prints "[ default-clause ]", a bracket with
      *> no ellipsis, so an entry admits one DEFAULT clause. The second is
      *> refused at the closed-format screen, COBOL2423 (kb/Work PB5577:
      *> the sub-figure's clauses are counted as elements of the entry).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577D2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 IN-A     PIC 9 DEFAULT 1 DEFAULT 2 DESTINATION OUT-A.
       01 OUT-A       PIC 9.
       PROCEDURE DIVISION.
           VALIDATE IN-REC
           STOP RUN.
      *>--- test
      *> id: pb5577-default-contained-subscripted
      *> rules: [GR-13.18.17.4-1, GR-13.18.17.4-2, GR-13.18.18.4-6, GR-13.18.27.4-2, GR-8.4.6.2.1-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> The container's GLOBAL R writes DEFAULT D(J), over its local
      *> table T and local subscript J, and DESTINATION G-OUT(K), over
      *> global items. An intermediate program declares its own D and J,
      *> and the innermost program, which validates R, its own T and D.
      *> Every word of the clauses is written in the outermost program,
      *> so each names that program's item (ISO §2023:8.4.6.2.1 GR3a): A
      *> holds a space, so its default is D(2) = 4 (§2023:13.18.17.4 GR1,
      *> GR2), moved to G-OUT(3) (§2023:13.18.18.4 GR6); the inner D and T
      *> keep 7 and 9 (kb/Work PB5577 review R2-1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577SO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R GLOBAL.
          05 A PIC 9 DEFAULT D(J) DESTINATION G-OUT(K).
       01 T.
          05 D PIC 9 OCCURS 3 VALUE 4.
       01 J PIC 9 VALUE 2.
       01 K PIC 9 VALUE 3 GLOBAL.
       01 G-T GLOBAL.
          05 G-OUT PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
           MOVE ZEROS TO G-T
           CALL "PB5577SM"
           DISPLAY "OUTER " G-T
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577SM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9 VALUE 8.
       01 J PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           CALL "PB5577SI"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577SI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9 VALUE 9.
       01 D PIC 9 VALUE 7.
       PROCEDURE DIVISION.
           MOVE SPACES TO R
           VALIDATE R
           DISPLAY "INNER " D T
           GOBACK.
       END PROGRAM PB5577SI.
       END PROGRAM PB5577SM.
       END PROGRAM PB5577SO.
      *>--- test
      *> id: pb5577-default-pointer-subject
      *> rules: [SR-13.18.17.3-1]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.17.3 SR1 (ISO/IEC 1989:2002 §13.16.16.2 SR1):
      *> "The subject of the entry shall not be of class index, object, or
      *> pointer." A DEFAULT clause on a USAGE POINTER item is refused by
      *> name, COBOL9097 (kb/Work PB5577), whether or not a VALIDATE
      *> statement reaches the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577DP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR-REC.
          05 PTR      USAGE POINTER DEFAULT NULL.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
      *>--- test
      *> id: pb5577-default-move-invalid
      *> rules: [SR-13.18.17.3-2]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.17.3 SR2 (ISO/IEC 1989:2002 §13.16.16.2 SR2):
      *> literal-1 or identifier-1 "shall be valid as a sending operand for
      *> a MOVE statement specifying the subject of the entry as the
      *> receiving operand". A numeric literal does not move to an
      *> alphabetic item (§2023:14.9.25.3 SR10), so the clause is refused
      *> through the MOVE statement's own screen, COBOL0819.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577DM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 IN-A     PIC A(2) DEFAULT 5.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
      *>--- test
      *> id: pb5577-default-contained-local
      *> rules: [SR-13.18.17.3-2, GR-13.18.17.4-1, GR-13.18.17.4-2, GR-13.18.18.4-6, GR-13.18.27.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> A GLOBAL record's DEFAULT clause names D, a local item of the
      *> program that declares the record: legal, since the DEFAULT clause
      *> has no global-name rule (ISO §2002:13.16.16.2 has SR1 and SR2
      *> only; the DESTINATION clause's SR3 governs identifier-1 of that
      *> clause alone, and G-OUT is global). The contained program
      *> validates R (§2023:13.18.27.4 GR2): A holds a space, invalid on
      *> format for a numeric item, so its default is D's value, 5
      *> (§2023:13.18.17.4 GR1, GR2), which moves to G-OUT
      *> (§2023:13.18.18.4 GR6). kb/Work PB5577 review R2-1: the clause's
      *> D was looked up in the contained program, COBOL1639.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577LO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R GLOBAL.
          05 A PIC 9 DEFAULT D DESTINATION G-OUT.
       01 D PIC 9 VALUE 5.
       01 G-OUT PIC 9 VALUE 0 GLOBAL.
       PROCEDURE DIVISION.
           CALL "PB5577LI"
           DISPLAY "OUTER " G-OUT
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577LI.
       PROCEDURE DIVISION.
           MOVE SPACES TO R
           VALIDATE R
           GOBACK.
       END PROGRAM PB5577LI.
       END PROGRAM PB5577LO.
