      *>--- conformance-case
      *> id: pb7993_statement_operands_left_to_right
      *> rules: [GR-14.6.4-7, GR-8.4.3.2.4-1, 2014-GR-14.6.4-p2,
      *>    2014-FMT-14.9.44.1, 2014-GR-14.6.4-7, GR-14.6.4-p2,
      *>    2002-GR-14.5.4-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:14.6.4 (§2002:14.5.4, §2014:14.6.4), the last
      *> paragraph: "... the identifiers within a statement are
      *> evaluated in left to right order as the first operation of
      *> the execution of that statement."
      *> A function's value "is determined when the function is
      *> referenced at runtime" (§2023:8.4.3.2.4 GR1), so the value of
      *> an operand to the LEFT of a user-defined function's reference
      *> is taken before the function runs, and the value of one to
      *> its RIGHT after.
      *> P7993T and P7993N store "zzzz" into the external item X and 2
      *> into the external item N, and return "aaaa" and 1. P7993B
      *> stores B"0000" into BX and returns B"1111". Before each
      *> statement X is "aaaa", N is 4 and BX is B"1010".
      *> DERIVATION. Left of the function X is aaaa and N is 04; right
      *> of it X is zzzz and N is 02. DISPLAY gives AAAA, aaaa, the
      *> first character of TT, zzzz and 02; TE (N) is TE (4) before the
      *> function and TE (2) after it; STRING sends aaaa04aaaazzzz,
      *> and aaaa04 where 04 is delimited by "aaaa", which it does not
      *> contain; UNSTRING of aaaa delimited by aaaa stores one empty
      *> field and has examined every character, so A2 keeps its q;
      *> INSPECT counts the two a's of "baaz", replaces aaaa
      *> by aaaa and converts a to a, so the z's stay; 4 + 1 = 5;
      *> 1 + 2 = 3; 1 - 4 = -3; 4 * 1 = 4; 4 / 1 = 4; 4 * 2 + 1 = 9;
      *> 1 + 2 ** 2 = 5; B"1010" B-AND B"1111" is B"1010"; the CALL
      *> passes aaaa, 04 and 1; each condition compares aaaa with
      *> aaaa, 5 with 5, or 4 with 4; INITIALIZE moves aaaa.
      *> WHY IT CAN FAIL. An activation that runs before the other
      *> operands of its statement are read gives zzzz and 02 on its
      *> left (kb/Work PB7993).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P7993T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) EXTERNAL.
       01 N PIC 9(2) EXTERNAL.
       LINKAGE SECTION.
       01 RES PIC X(4).
       PROCEDURE DIVISION RETURNING RES.
       M-P.
           MOVE "zzzz" TO X
           MOVE 2 TO N
           MOVE "aaaa" TO RES
           GOBACK.
       END FUNCTION P7993T.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P7993N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) EXTERNAL.
       01 N PIC 9(2) EXTERNAL.
       LINKAGE SECTION.
       01 RES PIC 9.
       PROCEDURE DIVISION RETURNING RES.
       M-P.
           MOVE "zzzz" TO X
           MOVE 2 TO N
           MOVE 1 TO RES
           GOBACK.
       END FUNCTION P7993N.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P7993B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BX PIC 1(4) EXTERNAL.
       LINKAGE SECTION.
       01 RES PIC 1(4).
       PROCEDURE DIVISION RETURNING RES.
       M-P.
           MOVE B"0000" TO BX
           MOVE B"1111" TO RES
           GOBACK.
       END FUNCTION P7993B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7993STM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION P7993T
           FUNCTION P7993N
           FUNCTION P7993B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) EXTERNAL.
       01 N PIC 9(2) EXTERNAL.
       01 NX REDEFINES N PIC XX.
       01 BX PIC 1(4) EXTERNAL.
       01 S PIC X(20).
       01 A1 PIC X(4).
       01 A2 PIC X(4).
       01 CT PIC 9(2).
       01 R PIC S9(4).
       01 RE PIC ---9.
       01 BR PIC 1(4).
       01 TT PIC X(5) VALUE "12345".
       01 T REDEFINES TT.
          05 TE PIC X OCCURS 5.
       01 G.
          05 GN PIC 9(2).
          05 GX PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM INI
           DISPLAY "DISPLAY " FUNCTION UPPER-CASE (X) X
               TT (FUNCTION P7993N:1) X NX
           PERFORM INI
           DISPLAY "TABLE " TE (N) TT (FUNCTION P7993N:1) TE (N)
           PERFORM INI
           MOVE SPACES TO S
           STRING X N FUNCTION P7993T X DELIMITED BY SIZE INTO S
           DISPLAY "STRING " S (1:14) "."
           PERFORM INI
           MOVE SPACES TO S
           STRING X DELIMITED BY SIZE N DELIMITED BY FUNCTION P7993T
               INTO S
           DISPLAY "DELIMITED " S (1:8) "."
           PERFORM INI
           MOVE "q" TO A1 A2
           UNSTRING X DELIMITED BY FUNCTION P7993T INTO A1 A2
           DISPLAY "UNSTRING " A1 A2 "."
           PERFORM INI
           MOVE 0 TO CT
           MOVE "abaaz" TO S
           INSPECT S TALLYING CT FOR ALL X (1:1)
               AFTER INITIAL FUNCTION P7993T (1:1)
           IF CT = 2 DISPLAY "TALLYING OK"
             ELSE DISPLAY "TALLYING WRONG" END-IF
           PERFORM INI
           MOVE "aaaazzzz" TO S
           INSPECT S REPLACING ALL X BY FUNCTION P7993T
           DISPLAY "REPLACING " S (1:8)
           PERFORM INI
           MOVE "bbbbzzzz" TO S
           INSPECT S CONVERTING X (1:1) TO FUNCTION P7993T (1:1)
           DISPLAY "CONVERTING " S (1:8)
           PERFORM INI
           ADD N FUNCTION P7993N GIVING R
           PERFORM SHOW-R
           PERFORM INI
           ADD FUNCTION P7993N N GIVING R
           PERFORM SHOW-R
           PERFORM INI
           SUBTRACT N FROM FUNCTION P7993N GIVING R
           PERFORM SHOW-R
           PERFORM INI
           MULTIPLY N BY FUNCTION P7993N GIVING R
           PERFORM SHOW-R
           PERFORM INI
           DIVIDE N BY FUNCTION P7993N GIVING R
           PERFORM SHOW-R
           PERFORM INI
           COMPUTE R = N * 2 + FUNCTION P7993N
           PERFORM SHOW-R
           PERFORM INI
           COMPUTE R = FUNCTION P7993N + N ** 2
           PERFORM SHOW-R
           PERFORM INI
           COMPUTE BR = BX B-AND FUNCTION P7993B
           IF BR = B"1010" DISPLAY "BOOLEAN OK"
             ELSE DISPLAY "BOOLEAN WRONG" END-IF
           PERFORM INI
           CALL "P7993SUB" AS NESTED
               USING BY CONTENT X BY CONTENT N
               BY CONTENT FUNCTION P7993N
           PERFORM INI
           IF X = FUNCTION P7993T DISPLAY "RELATION OK"
             ELSE DISPLAY "RELATION WRONG" END-IF
           PERFORM INI
           IF N + 1 = FUNCTION P7993N + 4 DISPLAY "SUM OK"
             ELSE DISPLAY "SUM WRONG" END-IF
           PERFORM INI
           IF X = "q" OR FUNCTION P7993T DISPLAY "ABBREVIATED OK"
             ELSE DISPLAY "ABBREVIATED WRONG" END-IF
           PERFORM INI
           EVALUATE X ALSO N ALSO FUNCTION P7993N
             WHEN "aaaa" ALSO 4 ALSO 1 DISPLAY "SUBJECTS OK"
             WHEN OTHER DISPLAY "SUBJECTS WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE "aaaa"
             WHEN X THRU FUNCTION P7993T DISPLAY "RANGE OK"
             WHEN OTHER DISPLAY "RANGE WRONG"
           END-EVALUATE
           PERFORM INI
           INITIALIZE G REPLACING ALPHANUMERIC BY X
               NUMERIC BY FUNCTION P7993N
           IF GN = 1 DISPLAY "INITIALIZE " GX
             ELSE DISPLAY "INITIALIZE WRONG" END-IF
           STOP RUN.
       INI.
           MOVE "aaaa" TO X
           MOVE 4 TO N
           MOVE B"1010" TO BX.
       SHOW-R.
           MOVE R TO RE
           DISPLAY "ARITHMETIC " RE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7993SUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X(4).
       01 P2 PIC 9(2).
       01 P2X REDEFINES P2 PIC XX.
       01 P3 PIC 9.
       01 P3X REDEFINES P3 PIC X.
       PROCEDURE DIVISION USING P1 P2 P3.
       M-P.
           DISPLAY "CALL " P1 P2X P3X
           GOBACK.
       END PROGRAM P7993SUB.
       END PROGRAM P7993STM.
