      *>--- conformance-case
      *> id: pb5577-validate-relation-after-content-function
      *> rules: [GR-14.9.50.4-4, GR-14.9.50.4-5, GR-13.18.31.4-2,
      *>    GR-8.4.3.2.4-1, 2014-GR-13.18.31.3-2, 2014-GR-13.18.31.3-3,
      *>    2014-GR-14.9.46.3-5, 2014-GR-14.9.46.3-4, 2002-GR-14.8.46.3-5,
      *>    2002-GR-13.16.29.3-2, 2002-GR-13.16.29.3-3,
      *>    GR-13.18.31.4-3, 2002-GR-14.8.46.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.50 VALIDATE (§2002:14.8.46): an element with a
      *> content check whose WHEN phrase activates a function and an
      *> INVALID clause. TRACE5 displays its argument and returns 1:
      *> "CHECK A"/"CHECK E" is a content check (stage three) of A or
      *> of one occurrence of E, "CHECK a"/"CHECK e" a relation check
      *> (stage four).
      *>   - each stage runs for every element before the next
      *>     (§2023:14.9.50.4 GR4), so every CHECK A/E precedes every
      *>     CHECK a/e;
      *>   - a function is activated when its condition is evaluated
      *>     (§2023:8.4.3.2.4 GR1), once per check: the content check is
      *>     never asked again by stage four;
      *>   - indicators are per occurrence (GR5), and "a data item that
      *>     is invalid on content does not undergo a relation check"
      *>     (GR5; §2023:13.18.31.4 GR2); an elementary item invalid on
      *>     format undergoes no content check (GR5).
      *> Run 1, all valid: CHECK A, E, E, E, then a, e, e, e.
      *> Run 2, FLAG "Y": the same, and EC-VALIDATE-RELATION.
      *> Run 3, FLAG "Y", G holds "Z1X2": A is invalid on content, E(2)
      *> on format, E(3) on content; only E(1) is checked on relation.
      *> Run 4, the same content with EC-VALIDATE-CONTENT checking off:
      *> stage three still runs before stage four reads its answer, so
      *> the checks and their order are run 3's. In runs 3 and 4
      *> EC-VALIDATE-FORMAT is the first condition raised, so its
      *> declarative alone runs (§2023:14.9.49.4 GR11).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRACE5.
       DATA DIVISION.
       LINKAGE SECTION.
       01  TAG           PIC X.
       01  RES           PIC 9.
       PROCEDURE DIVISION USING TAG RETURNING RES.
           DISPLAY "CHECK " TAG
           MOVE 1 TO RES
           GOBACK.
       END FUNCTION TRACE5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TRACE5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FLAG          PIC X VALUE "N".
       01  G.
           05  A         PIC X VALUE "A"
                         INVALID WHEN FUNCTION TRACE5("a") = 0
                         INVALID WHEN FLAG = "Y".
               88  VALUE "A" VALID WHEN FUNCTION TRACE5("A") = 1.
           05  T         OCCURS 3.
               10  E     PIC 9 VALUE 1
                         INVALID WHEN FUNCTION TRACE5("e") = 0
                         INVALID WHEN FLAG = "Y".
                   88  VALUE 1 VALID WHEN FUNCTION TRACE5("E") = 1.
       01  G-X REDEFINES G PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FORMAT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-F.
           DISPLAY "  EC-VALIDATE-FORMAT".
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  EC-VALIDATE-CONTENT".
       D-RELATION SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-RELATION.
       D-R.
           DISPLAY "  EC-VALIDATE-RELATION".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 valid"
           VALIDATE G
           DISPLAY "2 relation"
           MOVE "Y" TO FLAG
           VALIDATE G
           DISPLAY "3 content and format"
           MOVE "Z1X2" TO G-X
           VALIDATE G
           DISPLAY "4 content checking off"
           >>TURN EC-VALIDATE-CONTENT CHECKING OFF
           VALIDATE G
           STOP RUN.
       END PROGRAM PB5577F.
