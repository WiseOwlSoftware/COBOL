*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4219_apply_commit_nearer_global_file_beats_farther_index_name
*> rules: [SR-12.4.6.3.3-11, GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4219 - ISO 8.4.6.2.1 3) b): when the name is not declared in source element B, the referenced item is the
*> one of the NEAREST containing element that declares it. PB4219A declares the GLOBAL table T1 whose INDEXED BY phrase
*> names RELF; PB4219B, contained in it, declares the file RELF IS GLOBAL; PB4219C, contained in PB4219B, writes
*> APPLY COMMIT ON RELF. PB4219B's file is the nearer declaration, so the clause names a file of a containing element
*> declared with the GLOBAL clause, which ISO 12.4.6.3.3 SR11 refuses: "Where a file or record area is declared with the
*> GLOBAL clause, it may only be specified in the APPLY COMMIT clause of the same source element" (COBOL4709). Fails if
*> the clause is accepted, or refused as an index-name (the farther declaration).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4219A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 IS GLOBAL.
          05 E PIC X OCCURS 3 INDEXED BY RELF.
       PROCEDURE DIVISION.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4219B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb4219b.dat".
       DATA DIVISION.
       FILE SECTION.
       FD RELF IS GLOBAL.
       01 RR PIC X(4).
       PROCEDURE DIVISION.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4219C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB4219C.
       END PROGRAM PB4219B.
       END PROGRAM PB4219A.
*>--- test
*> id: pb3338_apply_commit_sr2_sort_file
*> rules: [SR-12.4.6.3.3-2]
*> portable: unverified
*>---
*> kb/Work PB3338 - ISO 12.4.6.3.3 SR2: "File-name-1 shall not represent a sort-merge file, nor a file used by report writer."
*> The shape: a sort-merge file (SD SRT) named beside a RELATIVE file. The clause is accepted for a RELATIVE file, so the only refusal this program can
*> draw is SR2's own, by name (COBOL4709). Fails if the clause is accepted or refused for another reason.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338s2.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
           SELECT SRT ASSIGN TO "pb3338s2.srt".
       I-O-CONTROL.
           APPLY COMMIT ON RELF SRT.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       SD SRT.
       01 SREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).

       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: pb3338_apply_commit_sr3_repeated_item
*> rules: [SR-12.4.6.3.3-3]
*> portable: unverified
*>---
*> kb/Work PB3338 - ISO 12.4.6.3.3 SR3: "Multiple instances of Identifier-1 shall represent different non-overlapping 01 or 77 level data-items in the linkage, working-storage and local-storage sections."
*> The shape: the same 01 item named twice. The clause is accepted for a RELATIVE file, so the only refusal this program can
*> draw is SR3's own, by name (COBOL4709). Fails if the clause is accepted or refused for another reason.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338R3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338r3.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-A WS-A.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-A PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: pb3338_apply_commit_sr3_subordinate_item
*> rules: [SR-12.4.6.3.3-3]
*> portable: unverified
*>---
*> kb/Work PB3338 - ISO 12.4.6.3.3 SR3: "Multiple instances of Identifier-1 shall represent different non-overlapping 01 or 77 level data-items in the linkage, working-storage and local-storage sections."
*> The shape: identifier-1 is a level-05 item, not a 01 or 77 item. The clause is accepted for a RELATIVE file, so the only refusal this program can
*> draw is SR3's own, by name (COBOL4709). Fails if the clause is accepted or refused for another reason.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338s3.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-PART.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-GRP.
           05 WS-PART PIC X(4).
           05 WS-REST PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: pb3338_apply_commit_no_operand
*> rules: [SR-12.4.6.3.3-4, FMT-12.4.6.3.2]
*> portable: unverified
*>---
*> kb/Work PB3338 (and PB1096) - ISO 12.4.6.3.3 SR4: "At least one file or data-item shall be specified." The
*> general format repeats an all-optional pair, so `APPLY COMMIT ON.` is a spelling of the format and parses; SR4
*> is the syntax rule that refuses it, by name (COBOL4709), where the grammar used to fail with an anonymous
*> parse error. Fails if the clause is accepted or refused by a generic syntax error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338NO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338no.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb3338_apply_commit_sr5_recursive_program
*> rules: [SR-12.4.6.3.3-5]
*> portable: unverified
*>---
*> kb/Work PB3338 - ISO 12.4.6.3.3 SR5: "This clause shall not be specified in a recursive source element."
*> The shape: the clause in a program with the RECURSIVE attribute. The clause is accepted for a RELATIVE file, so the only refusal this program can
*> draw is SR5's own, by name (COBOL4709). Fails if the clause is accepted or refused for another reason.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S5 RECURSIVE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338s5.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).

       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: pb3338_apply_commit_sr6_factory
*> rules: [SR-12.4.6.3.3-6, SR-9.1.18.6-p1]
*> portable: unverified
*>---
*> kb/Work PB3338 - ISO 12.4.6.3.3 SR6: "This clause shall not be specified in a class, factory, or interface
*> definition." and ISO 9.1.18.6: "APPLY COMMIT clauses, and the COMMIT and ROLLBACK statements are not permitted
*> in factory and object classes". The shape: a factory definition's I-O-CONTROL paragraph writes the clause over
*> its own RELATIVE file. A class definition's own environment division has no INPUT-OUTPUT SECTION (12.4.3 SR1),
*> so a factory or an instance definition is where the clause can be written. The clause is accepted for a
*> RELATIVE file in a program, so the only refusal this program can draw is SR6's, by name (COBOL4709).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB3338F6 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338f6.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       END FACTORY.
       END CLASS PB3338F6.
*>--- test
*> id: pb3338_apply_commit_sr7_object_reference
*> rules: [SR-12.4.6.3.3-7, SR-9.1.18.6-p1]
*> portable: unverified
*>---
*> kb/Work PB3338 - ISO 12.4.6.3.3 SR7: "APPLY COMMIT clauses shall not include data items containing object-reference data items."
*> The shape: identifier-1 is a level-01 universal object reference. The clause is accepted for a RELATIVE file, so the only refusal this program can
*> draw is SR7's own, by name (COBOL4709). Fails if the clause is accepted or refused for another reason.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S7.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338s7.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-OBJ.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: pb3338_apply_commit_sr8_odo_dependency
*> rules: [SR-12.4.6.3.3-8]
*> portable: unverified
*>---
*> kb/Work PB3338 - ISO 12.4.6.3.3 SR8: "the 01 or 77 level data items that contain or refer to them shall each either or neither be specified in the list of identifiers"
*> The shape: WS-T (OCCURS DEPENDING ON WS-N) named without WS-N, the 01 item it depends on. The clause is accepted for a RELATIVE file, so the only refusal this program can
*> draw is SR8's own, by name (COBOL4709). Fails if the clause is accepted or refused for another reason.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338s8.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-T.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-N PIC 9 VALUE 1.
       01 WS-T.
           05 WS-E PIC X OCCURS 1 TO 5 DEPENDING ON WS-N.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
