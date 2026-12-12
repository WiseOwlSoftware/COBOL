*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb764_format_keywords_not_names
*> rules: [SR-8.3.2.1-1]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB764 - a general-format KEYWORD with no lexer token is a
      *> USE of that word (ISO 5.2.2 "Keywords are reserved words or
      *> context-sensitive words"; 5.2.3 for optional words), never the
      *> user-defined word or system-name 8.3.2.1 1) governs ("Reserved words
      *> shall not be used as user-defined words or system-names"). Every word
      *> below that the grammar recognizes by TEXT is 8.9-RESERVED at 2014
      *> (reserved-words.json r2014): COBOL, NESTED, LOCALE, SYSTEM-DEFAULT,
      *> USER-DEFAULT. Each now parses as `formatWord`, which the 8.9 funnel
      *> never meets, so this program compiles with no COBOL0901 - where
      *> the funnel used to keep a ladder of per-slot exemptions instead.
      *>   11.9.7   ENTRY-CONVENTION IS COBOL      (the 2014 clause)
      *>   12.3.6.2 CHARACTER CLASSIFICATION IS SYSTEM-DEFAULT
      *>   12.3.7.2 LOCALE locale-name-1 IS literal-4 / ALPHABET IS LOCALE
      *>   14.9.39  SET ... TO LOCALE LC_ALL / SET LOCALE LC_ALL TO ...
      *>   14.9.4.2 CALL literal-1 AS NESTED (Format 2)
      *> Expected output, from the statements alone: the nested program
      *> displays the BY CONTENT argument (GOT 7), then the outer one its
      *> closing line. No locale-dependent value is displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB764FMTKW.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X CHARACTER CLASSIFICATION IS SYSTEM-DEFAULT.
       SPECIAL-NAMES.
           ALPHABET CUR IS LOCALE EN
           LOCALE EN IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC X(1) VALUE SPACE.
       01 SAVED USAGE POINTER.
       01 N PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           SET SAVED TO LOCALE LC_ALL
           SET LOCALE LC_ALL TO USER-DEFAULT
           SET LOCALE LC_ALL TO SAVED
           CALL "PB764IN" AS NESTED USING BY CONTENT N
           DISPLAY "FORMAT KEYWORDS OK"
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB764IN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9.
       PROCEDURE DIVISION USING A.
       M.
           DISPLAY "GOT " A.
       END PROGRAM PB764IN.
       END PROGRAM PB764FMTKW.
*>--- test
*> id: pb65-repository-intrinsic-name-as-data-name
*> rules: [SR-8.3.2.1-5, FMT-15.43.2]
*> portable: unverified
*>---
      *> ISO 8.3.2.1 rule 5: an intrinsic-function-name "identified in a function-specifier in the REPOSITORY
      *> paragraph" shall not be used as a user-defined word. Under `FUNCTION HIGHEST-ALGEBRAIC INTRINSIC` a table
      *> named HIGHEST-ALGEBRAIC compiled clean and `HIGHEST-ALGEBRAIC(A1)` silently read the table element where
      *> 15.43.4 r2 requires +999 (kb/Work PB65, FMT-15.43.2). COBOL1649 at the declaration now.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB65NR5DATA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION HIGHEST-ALGEBRAIC INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 HIGHEST-ALGEBRAIC PIC S999 OCCURS 3 TIMES.
       01 A1 PIC S999 VALUE 2.
       01 R1 PIC S9(6)V999.
       PROCEDURE DIVISION.
           MOVE HIGHEST-ALGEBRAIC(A1) TO R1.
           STOP RUN.
*>--- test
*> id: pb65_repository_r5_intrinsic_names
*> rules: [SR-8.3.2.1-5, FMT-15.43.2, FMT-15.58.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB65 (FMT-15.43.2 / FMT-15.58.2). ISO §2023:8.3.2.1 SR5:
      *> "Intrinsic-function-names may be used as user-defined words and
      *> system-names, except for … intrinsic function names identified in a
      *> function-specifier in the REPOSITORY paragraph." So a source unit with
      *> no REPOSITORY may name a table SQRT and an item MOD (§2023:8.4.3.2.3 SR2 —
      *> without the REPOSITORY entry the FUNCTION-less spelling is a data
      *> reference, and FUNCTION SQRT(…) is still the function), while a unit
      *> whose REPOSITORY identifies HIGHEST-ALGEBRAIC makes HIGHEST-ALGEBRAIC(A1)
      *> the function reference — +999 for a PIC S999 argument (§2023:15.43.4 RV2),
      *> −999 for LOWEST-ALGEBRAIC (§2023:15.58.4) — and may not declare that name
      *> (the negatives pb65-repository-intrinsic-name-as-data-name /
      *> pb65-repository-all-intrinsic-name-as-user-word). Before this the
      *> declaration compiled clean and the reference silently read the table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB65R5MAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 SQRT PIC 9 OCCURS 3 TIMES VALUE 7.
       01 MOD PIC 9 VALUE 4.
       01 R1 PIC 9.
       PROCEDURE DIVISION.
           MOVE SQRT(2) TO R1.
           DISPLAY "T1 SQRT(2) data-name=" R1.
           MOVE MOD TO R1.
           DISPLAY "T2 MOD data-name=" R1.
           MOVE FUNCTION SQRT(16) TO R1.
           DISPLAY "T3 FUNCTION SQRT(16)=" R1.
           CALL "PB65R5SUB".
           GOBACK.
       END PROGRAM PB65R5MAIN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB65R5SUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION HIGHEST-ALGEBRAIC INTRINSIC
           FUNCTION LOWEST-ALGEBRAIC INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC S999 VALUE 2.
       01 R2 PIC -9(6).9(3).
       PROCEDURE DIVISION.
           MOVE HIGHEST-ALGEBRAIC(A1) TO R2.
           DISPLAY "T4 HIGHEST-ALGEBRAIC(A1)=" R2.
           MOVE LOWEST-ALGEBRAIC(A1) TO R2.
           DISPLAY "T5 LOWEST-ALGEBRAIC(A1)=" R2.
           GOBACK.
       END PROGRAM PB65R5SUB.
*>--- test
*> id: pb65-repository-all-intrinsic-name-as-user-word
*> rules: [SR-8.3.2.1-5, FMT-15.58.2]
*> portable: unverified
*>---
      *> ISO 8.3.2.1 rule 5 under `FUNCTION ALL INTRINSIC` (12.3.8 GR14 - every intrinsic-function-name is
      *> identified): a paragraph named MOD, an index-name ABS and a file-name LENGTH-OF are user-defined words
      *> spelling identified intrinsic-function-names (LENGTH itself is a reserved word). kb/Work PB65
      *> (FMT-15.58.2): `01 LOWEST-ALGEBRAIC PIC S999 VALUE -12.` compiled clean under FUNCTION ALL INTRINSIC.
      *> COBOL1649 at each declaration funnel.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB65NR5ALL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LOWEST-ALGEBRAIC PIC S999 VALUE -12.
       01 T.
          05 E PIC 9 OCCURS 3 TIMES INDEXED BY ABS.
       PROCEDURE DIVISION.
       MOD.
           STOP RUN.
