      *>--- conformance-case
      *> id: pb8252_prohibited_past_each_statement
      *> rules: [GR-14.7.4.3-7, 2014-GR-14.7.3.2-7, GR-14.7.7-4,
      *>    DOC-A.1-70]
      *> accept: {from: 2014}
      *> requires: [A.3-9, A.3-14, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> PB8252 - ROUNDED MODE IS PROHIBITED and a value too far from
      *> zero, in each arithmetic statement and each checking state.
      *>
      *> ISO 14.7.4.3 rule 7 (14.7.3.2 rule 7 of 2014): "If the
      *> PROHIBITED phrase is specified, and the arithmetic value cannot
      *> be represented exactly in the resultant identifier, the
      *> EC-SIZE-TRUNCATION exception condition is set to exist, the
      *> size error condition exists, and the content of the resultant
      *> identifier is unchanged". 14.7.7 rule 4 b: "only that data item
      *> remains unchanged and processing proceeds to the next resulting
      *> data item to the right". 14.7.5: "If a NOT SIZE ERROR phrase is
      *> specified, it is ignored".
      *>
      *> Every receiver named A holds 7 before its statement and keeps
      *> it. W = 12345. The receivers beside it have no ROUNDED phrase
      *> and store the low-order digits (DOC-A.1-70):
      *>   ADD W TO A B C: 8 + 12345 = 12353, 9 + 12345 = 12354
      *>   ADD W 1 GIVING A B: 12346
      *>   MULTIPLY W BY 1 GIVING A C: 12345
      *>   DIVIDE .001 INTO A: 7000
      *>   DIVIDE 5 INTO W GIVING A B: 2469
      *>   DIVIDE W BY 2 GIVING A REMAINDER R: 12345 - 6172 * 2 = 1;
      *>     A is refused because 6172.5 has no representation
      *>   COMPUTE A B = 12345 * 100001 = 1234512345
      *>   ADD CORRESPONDING: 12352 (kept 7), 7 + 5 = 12, 7 + 992 = 999
      *>   SUBTRACT CORRESPONDING into signed items: 7 - 12345 (kept 7),
      *>     7 - 5 = 2, 7 - 992 = -985
      *> ADD 992 TO 8 = 1000 is one past the receiver and ADD 991 = 999
      *> is the largest it holds. DEFAULT ROUNDED MODE IS PROHIBITED
      *> gives a bare ROUNDED the same rule (14.7.4.3 rule 1), and a
      *> receiver without ROUNDED truncates (rule 2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8252S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 7.
       01 B PIC 9(3) VALUE 8.
       01 C PIC 9(3) VALUE 9.
       01 R PIC 9(3) VALUE 3.
       01 W PIC 9(5) VALUE 12345.
       01 SX PIC -(3)9.
       01 G1.
          02 X PIC 9(5) VALUE 12345.
          02 Y PIC 9(5) VALUE 5.
          02 Z PIC 9(5) VALUE 992.
       01 G2.
          02 X PIC S9(3) VALUE 7.
          02 Y PIC S9(3) VALUE 7.
          02 Z PIC S9(3) VALUE 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       TRUNC-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-TRUNCATION.
       TRUNC-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           ADD W TO A ROUNDED MODE IS PROHIBITED B C.
           DISPLAY "ADD TO     " A " " B " " C.
           ADD W 1 GIVING A ROUNDED MODE IS PROHIBITED B.
           DISPLAY "ADD GIVING " A " " B.
           SUBTRACT W FROM A ROUNDED MODE IS PROHIBITED.
           DISPLAY "SUB FROM   " A.
           SUBTRACT 1 FROM W GIVING A ROUNDED MODE IS PROHIBITED B.
           DISPLAY "SUB GIVING " A " " B.
           MULTIPLY 500 BY A ROUNDED MODE IS PROHIBITED.
           DISPLAY "MUL BY     " A.
           MULTIPLY W BY 1 GIVING A ROUNDED MODE IS PROHIBITED C.
           DISPLAY "MUL GIVING " A " " C.
           DIVIDE .001 INTO A ROUNDED MODE IS PROHIBITED.
           DISPLAY "DIV INTO   " A.
           DIVIDE 5 INTO W GIVING A ROUNDED MODE IS PROHIBITED B.
           DISPLAY "DIV GIVING " A " " B.
           DIVIDE W BY 2 GIVING A ROUNDED MODE IS PROHIBITED
               REMAINDER R.
           DISPLAY "DIV REM    " A " " R.
           COMPUTE A ROUNDED MODE IS PROHIBITED B = W * 100001.
           DISPLAY "COMPUTE    " A " " B.
           ADD CORRESPONDING G1 TO G2 ROUNDED MODE IS PROHIBITED.
           PERFORM SHOW-G2.
           MOVE 7 TO X OF G2 Y OF G2 Z OF G2.
           SUBTRACT CORRESPONDING G1 FROM G2
               ROUNDED MODE IS PROHIBITED.
           PERFORM SHOW-G2.
           COMPUTE A ROUNDED MODE IS PROHIBITED = W
               NOT ON SIZE ERROR DISPLAY "BAD"
           END-COMPUTE.
           DISPLAY "NOT PHRASE " A.
           COMPUTE A ROUNDED MODE IS PROHIBITED = W
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "BAD"
           END-COMPUTE.
           DISPLAY "PHRASE     " A.
       >>TURN EC-SIZE-TRUNCATION CHECKING ON
           COMPUTE A ROUNDED MODE IS PROHIBITED = W.
       >>TURN EC-SIZE-TRUNCATION CHECKING OFF
           DISPLAY "CHECKED    " A.
           ADD 1 TO A ROUNDED MODE IS PROHIBITED.
           ADD 992 TO A ROUNDED MODE IS PROHIBITED.
           DISPLAY "ONE PAST   " A.
           ADD 991 TO A ROUNDED MODE IS PROHIBITED.
           DISPLAY "LARGEST    " A.
           CALL "PB8252T".
           STOP RUN.
       SHOW-G2.
           DISPLAY "CORR      " WITH NO ADVANCING.
           MOVE X OF G2 TO SX DISPLAY " " SX WITH NO ADVANCING.
           MOVE Y OF G2 TO SX DISPLAY " " SX WITH NO ADVANCING.
           MOVE Z OF G2 TO SX DISPLAY " " SX.
       END PROGRAM PB8252S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8252T.
       OPTIONS.
           DEFAULT ROUNDED MODE IS PROHIBITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 7.
       01 B PIC 9(3) VALUE 8.
       01 E PIC ZZ9 VALUE "  7".
       01 W PIC 9(5) VALUE 12345.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD W 1 GIVING A ROUNDED B E ROUNDED.
           DISPLAY "DEFAULT    " A " " B " " E.
           ADD W TO A ROUNDED MODE IS TRUNCATION.
           DISPLAY "OVERRIDDEN " A.
           GOBACK.
       END PROGRAM PB8252T.
