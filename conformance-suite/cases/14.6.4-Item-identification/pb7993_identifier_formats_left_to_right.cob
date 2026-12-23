      *>--- conformance-case
      *> id: pb7993_identifier_formats_left_to_right
      *> rules: [GR-14.6.4-7, GR-8.4.3.2.4-1, GR-8.4.3.4.4-1,
      *>    GR-8.4.3.9.4-1, SR-8.4.3.1.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:14.6.4 (§2002:14.5.4, §2014:14.6.4), the last
      *> paragraph: "... the identifiers within a statement are
      *> evaluated in left to right order as the first operation of
      *> the execution of that statement."
      *> Each statement below is written with every identifier format
      *> whose value program code computes: a user-defined function
      *> with the word FUNCTION, without it (§2023:8.4.3.2.3 SR2),
      *> with empty parentheses and reference-modified, an inline
      *> method invocation, an object property, and the last two on an
      *> object that a function returns.
      *> The code behind each format stores "zzzz" into the external
      *> item X and returns "aaaa". X is "aaaa" before each statement.
      *> DERIVATION. An operand to the left of the computed one is
      *> aaaa and one to its right is zzzz. UNSTRING of aaaa delimited
      *> by aaaa stores one empty field and leaves A2. The string
      *> after the first aaaa holds one more aaaa (and three zzzz).
      *> aaaa is replaced by aaaa. INITIALIZE moves aaaa, and edits
      *> aaaa as "aa aa". CALL activates AAAA, the program that X
      *> named. CANCEL cancels AAAA, which leaves ZZZZ in its
      *> last-used state (§2023:14.9.5.4), so its second CALL counts
      *> 2. LOWER-CASE of aaaa is aaaa, and it is an argument because
      *> an X passed BY REFERENCE is read by the routine, after every
      *> argument. ORD-MAX of aaaa, aaaa and zzzz is 3.
      *> WHY IT CAN FAIL. A format whose code runs before the operands
      *> to its left are read gives zzzz there: AAAA is not called,
      *> ZZZZ is cancelled, ORD-MAX is 1 (kb/Work PB7993, PB7922).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P79PRO IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC X(4).
       01 L2 PIC X(4).
       01 L3 PIC X(4).
       PROCEDURE DIVISION USING L1 L2 L3.
       END PROGRAM P79PRO.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P79F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) EXTERNAL.
       LINKAGE SECTION.
       01 RES PIC X(4).
       PROCEDURE DIVISION RETURNING RES.
       M-P.
           MOVE "zzzz" TO X
           MOVE "aaaa" TO RES
           GOBACK.
       END FUNCTION P79F.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P79C3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC X(4).
       01 L2 PIC X(4).
       01 L3 PIC X(4).
       01 RES PIC X(12).
       PROCEDURE DIVISION USING L1 L2 L3
           RETURNING RES.
       M-P.
           MOVE L1 TO RES (1:4)
           MOVE L2 TO RES (5:4)
           MOVE L3 TO RES (9:4)
           GOBACK.
       END FUNCTION P79C3.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P79O.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P79K.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES USAGE OBJECT REFERENCE P79K.
       PROCEDURE DIVISION RETURNING RES.
       M-P.
           INVOKE P79K "NEW" RETURNING RES
           GOBACK.
       END FUNCTION P79O.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P79IDF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P79K
           FUNCTION P79F
           FUNCTION P79C3
           FUNCTION P79O
           PROGRAM P79PRO
           PROPERTY P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) EXTERNAL.
       01 A USAGE OBJECT REFERENCE P79K.
       01 S PIC X(20).
       01 A1 PIC X(4).
       01 A2 PIC X(4).
       01 CT PIC 9.
       01 CTX REDEFINES CT PIC X.
       01 G.
          05 GX PIC X(4).
          05 GE PIC XXBXX.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE P79K "NEW" RETURNING A
           DISPLAY "FUNCTION"
           PERFORM INI
           DISPLAY X
               FUNCTION P79F
               X
           PERFORM INI
           STRING X
               FUNCTION P79F
               X DELIMITED BY SIZE INTO S
           DISPLAY S (1:12)
           PERFORM INI
           MOVE "q" TO A1 A2
           UNSTRING X DELIMITED BY
               FUNCTION P79F
               INTO A1 A2
           DISPLAY A1 A2 "."
           PERFORM INI
           MOVE 0 TO CT
           MOVE "aaaaaaaazzzzzzzzzzzz" TO S
           INSPECT S TALLYING CT FOR ALL X
               AFTER INITIAL
               FUNCTION P79F
           DISPLAY CTX
           PERFORM INI
           MOVE "aaaazzzz" TO S
           INSPECT S REPLACING ALL X BY
               FUNCTION P79F
           DISPLAY S (1:8)
           PERFORM INI
           INITIALIZE G REPLACING ALPHANUMERIC BY X
               ALPHANUMERIC-EDITED BY
               FUNCTION P79F
           DISPLAY G
           PERFORM INI
           CALL X AS P79PRO USING BY CONTENT X BY CONTENT
               FUNCTION P79F
               BY CONTENT X
           PERFORM INI
           CALL "ZZZZ"
           CANCEL X
               FUNCTION P79F
           CALL "ZZZZ"
           CANCEL "ZZZZ"
           PERFORM INI
           INVOKE A "SHOW" USING BY CONTENT X BY CONTENT
               FUNCTION P79F
               BY CONTENT X
           PERFORM INI
           DISPLAY A :: "CAT" (FUNCTION LOWER-CASE (X)
               FUNCTION P79F
               X)
           PERFORM INI
           DISPLAY P79C3(FUNCTION LOWER-CASE (X)
               FUNCTION P79F
               X)
           PERFORM INI
           MOVE FUNCTION ORD-MAX(X
               FUNCTION P79F
               X) TO CT
           DISPLAY CTX
           PERFORM INI
           IF X =
               FUNCTION P79F
               AND X = "zzzz" DISPLAY "OK"
               ELSE DISPLAY "WRONG" END-IF
           PERFORM INI
           IF X = "q" OR
               FUNCTION P79F
               DISPLAY "OK" ELSE DISPLAY "WRONG" END-IF
           PERFORM INI
           EVALUATE X ALSO
               FUNCTION P79F
               ALSO X
             WHEN "aaaa" ALSO "aaaa" ALSO "zzzz" DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE
               FUNCTION P79F
             WHEN X DISPLAY "WRONG"
             WHEN "aaaa" DISPLAY "OK"
           END-EVALUATE
           PERFORM INI
           EVALUATE X WHEN
               FUNCTION P79F
               DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE X ALSO X WHEN "aaaa" ALSO
               FUNCTION P79F
               DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE X = "aaaa" ALSO "aaaa" =
               FUNCTION P79F
               ALSO X = "zzzz"
             WHEN TRUE ALSO TRUE ALSO TRUE DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           DISPLAY "NO WORD"
           PERFORM INI
           DISPLAY X
               P79F
               X
           PERFORM INI
           STRING X
               P79F
               X DELIMITED BY SIZE INTO S
           DISPLAY S (1:12)
           PERFORM INI
           MOVE "q" TO A1 A2
           UNSTRING X DELIMITED BY
               P79F
               INTO A1 A2
           DISPLAY A1 A2 "."
           PERFORM INI
           MOVE 0 TO CT
           MOVE "aaaaaaaazzzzzzzzzzzz" TO S
           INSPECT S TALLYING CT FOR ALL X
               AFTER INITIAL
               P79F
           DISPLAY CTX
           PERFORM INI
           MOVE "aaaazzzz" TO S
           INSPECT S REPLACING ALL X BY
               P79F
           DISPLAY S (1:8)
           PERFORM INI
           INITIALIZE G REPLACING ALPHANUMERIC BY X
               ALPHANUMERIC-EDITED BY
               P79F
           DISPLAY G
           PERFORM INI
           CALL X AS P79PRO USING BY CONTENT X BY CONTENT
               P79F
               BY CONTENT X
           PERFORM INI
           CALL "ZZZZ"
           CANCEL X
               P79F
           CALL "ZZZZ"
           CANCEL "ZZZZ"
           PERFORM INI
           INVOKE A "SHOW" USING BY CONTENT X BY CONTENT
               P79F
               BY CONTENT X
           PERFORM INI
           DISPLAY A :: "CAT" (FUNCTION LOWER-CASE (X)
               P79F
               X)
           PERFORM INI
           DISPLAY P79C3(FUNCTION LOWER-CASE (X)
               P79F
               X)
           PERFORM INI
           MOVE FUNCTION ORD-MAX(X
               P79F
               X) TO CT
           DISPLAY CTX
           PERFORM INI
           IF X =
               P79F
               AND X = "zzzz" DISPLAY "OK"
               ELSE DISPLAY "WRONG" END-IF
           PERFORM INI
           IF X = "q" OR
               P79F
               DISPLAY "OK" ELSE DISPLAY "WRONG" END-IF
           PERFORM INI
           EVALUATE X ALSO
               P79F
               ALSO X
             WHEN "aaaa" ALSO "aaaa" ALSO "zzzz" DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE
               P79F
             WHEN X DISPLAY "WRONG"
             WHEN "aaaa" DISPLAY "OK"
           END-EVALUATE
           PERFORM INI
           EVALUATE X WHEN
               P79F
               DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE X ALSO X WHEN "aaaa" ALSO
               P79F
               DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE X = "aaaa" ALSO "aaaa" =
               P79F
               ALSO X = "zzzz"
             WHEN TRUE ALSO TRUE ALSO TRUE DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           DISPLAY "NO WORD ()"
           PERFORM INI
           DISPLAY X
               P79F()
               X
           PERFORM INI
           STRING X
               P79F()
               X DELIMITED BY SIZE INTO S
           DISPLAY S (1:12)
           PERFORM INI
           MOVE "q" TO A1 A2
           UNSTRING X DELIMITED BY
               P79F()
               INTO A1 A2
           DISPLAY A1 A2 "."
           PERFORM INI
           MOVE 0 TO CT
           MOVE "aaaaaaaazzzzzzzzzzzz" TO S
           INSPECT S TALLYING CT FOR ALL X
               AFTER INITIAL
               P79F()
           DISPLAY CTX
           PERFORM INI
           MOVE "aaaazzzz" TO S
           INSPECT S REPLACING ALL X BY
               P79F()
           DISPLAY S (1:8)
           PERFORM INI
           INITIALIZE G REPLACING ALPHANUMERIC BY X
               ALPHANUMERIC-EDITED BY
               P79F()
           DISPLAY G
           PERFORM INI
           CALL X AS P79PRO USING BY CONTENT X BY CONTENT
               P79F()
               BY CONTENT X
           PERFORM INI
           CALL "ZZZZ"
           CANCEL X
               P79F()
           CALL "ZZZZ"
           CANCEL "ZZZZ"
           PERFORM INI
           INVOKE A "SHOW" USING BY CONTENT X BY CONTENT
               P79F()
               BY CONTENT X
           PERFORM INI
           DISPLAY A :: "CAT" (FUNCTION LOWER-CASE (X)
               P79F()
               X)
           PERFORM INI
           DISPLAY P79C3(FUNCTION LOWER-CASE (X)
               P79F()
               X)
           PERFORM INI
           MOVE FUNCTION ORD-MAX(X
               P79F()
               X) TO CT
           DISPLAY CTX
           PERFORM INI
           IF X =
               P79F()
               AND X = "zzzz" DISPLAY "OK"
               ELSE DISPLAY "WRONG" END-IF
           PERFORM INI
           IF X = "q" OR
               P79F()
               DISPLAY "OK" ELSE DISPLAY "WRONG" END-IF
           PERFORM INI
           EVALUATE X ALSO
               P79F()
               ALSO X
             WHEN "aaaa" ALSO "aaaa" ALSO "zzzz" DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE
               P79F()
             WHEN X DISPLAY "WRONG"
             WHEN "aaaa" DISPLAY "OK"
           END-EVALUATE
           PERFORM INI
           EVALUATE X WHEN
               P79F()
               DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE X ALSO X WHEN "aaaa" ALSO
               P79F()
               DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE X = "aaaa" ALSO "aaaa" =
               P79F()
               ALSO X = "zzzz"
             WHEN TRUE ALSO TRUE ALSO TRUE DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           DISPLAY "REF MOD"
           PERFORM INI
           DISPLAY X
               P79F() (1:4)
               X
           PERFORM INI
           STRING X
               P79F() (1:4)
               X DELIMITED BY SIZE INTO S
           DISPLAY S (1:12)
           PERFORM INI
           MOVE "q" TO A1 A2
           UNSTRING X DELIMITED BY
               P79F() (1:4)
               INTO A1 A2
           DISPLAY A1 A2 "."
           PERFORM INI
           MOVE 0 TO CT
           MOVE "aaaaaaaazzzzzzzzzzzz" TO S
           INSPECT S TALLYING CT FOR ALL X
               AFTER INITIAL
               P79F() (1:4)
           DISPLAY CTX
           PERFORM INI
           MOVE "aaaazzzz" TO S
           INSPECT S REPLACING ALL X BY
               P79F() (1:4)
           DISPLAY S (1:8)
           PERFORM INI
           INITIALIZE G REPLACING ALPHANUMERIC BY X
               ALPHANUMERIC-EDITED BY
               P79F() (1:4)
           DISPLAY G
           PERFORM INI
           CALL X AS P79PRO USING BY CONTENT X BY CONTENT
               P79F() (1:4)
               BY CONTENT X
           PERFORM INI
           CALL "ZZZZ"
           CANCEL X
               P79F() (1:4)
           CALL "ZZZZ"
           CANCEL "ZZZZ"
           PERFORM INI
           INVOKE A "SHOW" USING BY CONTENT X BY CONTENT
               P79F() (1:4)
               BY CONTENT X
           PERFORM INI
           DISPLAY A :: "CAT" (FUNCTION LOWER-CASE (X)
               P79F() (1:4)
               X)
           PERFORM INI
           DISPLAY P79C3(FUNCTION LOWER-CASE (X)
               P79F() (1:4)
               X)
           PERFORM INI
           MOVE FUNCTION ORD-MAX(X
               P79F() (1:4)
               X) TO CT
           DISPLAY CTX
           PERFORM INI
           IF X =
               P79F() (1:4)
               AND X = "zzzz" DISPLAY "OK"
               ELSE DISPLAY "WRONG" END-IF
           PERFORM INI
           IF X = "q" OR
               P79F() (1:4)
               DISPLAY "OK" ELSE DISPLAY "WRONG" END-IF
           PERFORM INI
           EVALUATE X ALSO
               P79F() (1:4)
               ALSO X
             WHEN "aaaa" ALSO "aaaa" ALSO "zzzz" DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE
               P79F() (1:4)
             WHEN X DISPLAY "WRONG"
             WHEN "aaaa" DISPLAY "OK"
           END-EVALUATE
           PERFORM INI
           EVALUATE X WHEN
               P79F() (1:4)
               DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE X ALSO X WHEN "aaaa" ALSO
               P79F() (1:4)
               DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE X = "aaaa" ALSO "aaaa" =
               P79F() (1:4)
               ALSO X = "zzzz"
             WHEN TRUE ALSO TRUE ALSO TRUE DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           DISPLAY "INLINE"
           PERFORM INI
           DISPLAY X
               A :: "MG"
               X
           PERFORM INI
           STRING X
               A :: "MG"
               X DELIMITED BY SIZE INTO S
           DISPLAY S (1:12)
           PERFORM INI
           MOVE "q" TO A1 A2
           UNSTRING X DELIMITED BY
               A :: "MG"
               INTO A1 A2
           DISPLAY A1 A2 "."
           PERFORM INI
           MOVE 0 TO CT
           MOVE "aaaaaaaazzzzzzzzzzzz" TO S
           INSPECT S TALLYING CT FOR ALL X
               AFTER INITIAL
               A :: "MG"
           DISPLAY CTX
           PERFORM INI
           MOVE "aaaazzzz" TO S
           INSPECT S REPLACING ALL X BY
               A :: "MG"
           DISPLAY S (1:8)
           PERFORM INI
           INITIALIZE G REPLACING ALPHANUMERIC BY X
               ALPHANUMERIC-EDITED BY
               A :: "MG"
           DISPLAY G
           PERFORM INI
           CALL X AS P79PRO USING BY CONTENT X BY CONTENT
               A :: "MG"
               BY CONTENT X
           PERFORM INI
           CALL "ZZZZ"
           CANCEL X
               A :: "MG"
           CALL "ZZZZ"
           CANCEL "ZZZZ"
           PERFORM INI
           INVOKE A "SHOW" USING BY CONTENT X BY CONTENT
               A :: "MG"
               BY CONTENT X
           PERFORM INI
           DISPLAY A :: "CAT" (FUNCTION LOWER-CASE (X)
               A :: "MG"
               X)
           PERFORM INI
           DISPLAY P79C3(FUNCTION LOWER-CASE (X)
               A :: "MG"
               X)
           PERFORM INI
           MOVE FUNCTION ORD-MAX(X
               A :: "MG"
               X) TO CT
           DISPLAY CTX
           PERFORM INI
           IF X =
               A :: "MG"
               AND X = "zzzz" DISPLAY "OK"
               ELSE DISPLAY "WRONG" END-IF
           PERFORM INI
           IF X = "q" OR
               A :: "MG"
               DISPLAY "OK" ELSE DISPLAY "WRONG" END-IF
           PERFORM INI
           EVALUATE X ALSO
               A :: "MG"
               ALSO X
             WHEN "aaaa" ALSO "aaaa" ALSO "zzzz" DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE
               A :: "MG"
             WHEN X DISPLAY "WRONG"
             WHEN "aaaa" DISPLAY "OK"
           END-EVALUATE
           PERFORM INI
           EVALUATE X WHEN
               A :: "MG"
               DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE X ALSO X WHEN "aaaa" ALSO
               A :: "MG"
               DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE X = "aaaa" ALSO "aaaa" =
               A :: "MG"
               ALSO X = "zzzz"
             WHEN TRUE ALSO TRUE ALSO TRUE DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           DISPLAY "PROPERTY"
           PERFORM INI
           DISPLAY X
               P OF A
               X
           PERFORM INI
           STRING X
               P OF A
               X DELIMITED BY SIZE INTO S
           DISPLAY S (1:12)
           PERFORM INI
           MOVE "q" TO A1 A2
           UNSTRING X DELIMITED BY
               P OF A
               INTO A1 A2
           DISPLAY A1 A2 "."
           PERFORM INI
           MOVE 0 TO CT
           MOVE "aaaaaaaazzzzzzzzzzzz" TO S
           INSPECT S TALLYING CT FOR ALL X
               AFTER INITIAL
               P OF A
           DISPLAY CTX
           PERFORM INI
           MOVE "aaaazzzz" TO S
           INSPECT S REPLACING ALL X BY
               P OF A
           DISPLAY S (1:8)
           PERFORM INI
           INITIALIZE G REPLACING ALPHANUMERIC BY X
               ALPHANUMERIC-EDITED BY
               P OF A
           DISPLAY G
           PERFORM INI
           CALL X AS P79PRO USING BY CONTENT X BY CONTENT
               P OF A
               BY CONTENT X
           PERFORM INI
           CALL "ZZZZ"
           CANCEL X
               P OF A
           CALL "ZZZZ"
           CANCEL "ZZZZ"
           PERFORM INI
           INVOKE A "SHOW" USING BY CONTENT X BY CONTENT
               P OF A
               BY CONTENT X
           PERFORM INI
           DISPLAY A :: "CAT" (FUNCTION LOWER-CASE (X)
               P OF A
               X)
           PERFORM INI
           DISPLAY P79C3(FUNCTION LOWER-CASE (X)
               P OF A
               X)
           PERFORM INI
           MOVE FUNCTION ORD-MAX(X
               P OF A
               X) TO CT
           DISPLAY CTX
           PERFORM INI
           IF X =
               P OF A
               AND X = "zzzz" DISPLAY "OK"
               ELSE DISPLAY "WRONG" END-IF
           PERFORM INI
           IF X = "q" OR
               P OF A
               DISPLAY "OK" ELSE DISPLAY "WRONG" END-IF
           PERFORM INI
           EVALUATE X ALSO
               P OF A
               ALSO X
             WHEN "aaaa" ALSO "aaaa" ALSO "zzzz" DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE
               P OF A
             WHEN X DISPLAY "WRONG"
             WHEN "aaaa" DISPLAY "OK"
           END-EVALUATE
           PERFORM INI
           EVALUATE X WHEN
               P OF A
               DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE X ALSO X WHEN "aaaa" ALSO
               P OF A
               DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE X = "aaaa" ALSO "aaaa" =
               P OF A
               ALSO X = "zzzz"
             WHEN TRUE ALSO TRUE ALSO TRUE DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           DISPLAY "OF FUNCTION"
           PERFORM INI
           DISPLAY X
               P OF P79O()
               X
           PERFORM INI
           STRING X
               P OF P79O()
               X DELIMITED BY SIZE INTO S
           DISPLAY S (1:12)
           PERFORM INI
           MOVE "q" TO A1 A2
           UNSTRING X DELIMITED BY
               P OF P79O()
               INTO A1 A2
           DISPLAY A1 A2 "."
           PERFORM INI
           MOVE 0 TO CT
           MOVE "aaaaaaaazzzzzzzzzzzz" TO S
           INSPECT S TALLYING CT FOR ALL X
               AFTER INITIAL
               P OF P79O()
           DISPLAY CTX
           PERFORM INI
           MOVE "aaaazzzz" TO S
           INSPECT S REPLACING ALL X BY
               P OF P79O()
           DISPLAY S (1:8)
           PERFORM INI
           INITIALIZE G REPLACING ALPHANUMERIC BY X
               ALPHANUMERIC-EDITED BY
               P OF P79O()
           DISPLAY G
           PERFORM INI
           CALL X AS P79PRO USING BY CONTENT X BY CONTENT
               P OF P79O()
               BY CONTENT X
           PERFORM INI
           CALL "ZZZZ"
           CANCEL X
               P OF P79O()
           CALL "ZZZZ"
           CANCEL "ZZZZ"
           PERFORM INI
           INVOKE A "SHOW" USING BY CONTENT X BY CONTENT
               P OF P79O()
               BY CONTENT X
           PERFORM INI
           DISPLAY A :: "CAT" (FUNCTION LOWER-CASE (X)
               P OF P79O()
               X)
           PERFORM INI
           DISPLAY P79C3(FUNCTION LOWER-CASE (X)
               P OF P79O()
               X)
           PERFORM INI
           MOVE FUNCTION ORD-MAX(X
               P OF P79O()
               X) TO CT
           DISPLAY CTX
           PERFORM INI
           IF X =
               P OF P79O()
               AND X = "zzzz" DISPLAY "OK"
               ELSE DISPLAY "WRONG" END-IF
           PERFORM INI
           IF X = "q" OR
               P OF P79O()
               DISPLAY "OK" ELSE DISPLAY "WRONG" END-IF
           PERFORM INI
           EVALUATE X ALSO
               P OF P79O()
               ALSO X
             WHEN "aaaa" ALSO "aaaa" ALSO "zzzz" DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE
               P OF P79O()
             WHEN X DISPLAY "WRONG"
             WHEN "aaaa" DISPLAY "OK"
           END-EVALUATE
           PERFORM INI
           EVALUATE X WHEN
               P OF P79O()
               DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE X ALSO X WHEN "aaaa" ALSO
               P OF P79O()
               DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE X = "aaaa" ALSO "aaaa" =
               P OF P79O()
               ALSO X = "zzzz"
             WHEN TRUE ALSO TRUE ALSO TRUE DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           DISPLAY "ON FUNCTION"
           PERFORM INI
           DISPLAY X
               P79O() :: "MG"
               X
           PERFORM INI
           STRING X
               P79O() :: "MG"
               X DELIMITED BY SIZE INTO S
           DISPLAY S (1:12)
           PERFORM INI
           MOVE "q" TO A1 A2
           UNSTRING X DELIMITED BY
               P79O() :: "MG"
               INTO A1 A2
           DISPLAY A1 A2 "."
           PERFORM INI
           MOVE 0 TO CT
           MOVE "aaaaaaaazzzzzzzzzzzz" TO S
           INSPECT S TALLYING CT FOR ALL X
               AFTER INITIAL
               P79O() :: "MG"
           DISPLAY CTX
           PERFORM INI
           MOVE "aaaazzzz" TO S
           INSPECT S REPLACING ALL X BY
               P79O() :: "MG"
           DISPLAY S (1:8)
           PERFORM INI
           INITIALIZE G REPLACING ALPHANUMERIC BY X
               ALPHANUMERIC-EDITED BY
               P79O() :: "MG"
           DISPLAY G
           PERFORM INI
           CALL X AS P79PRO USING BY CONTENT X BY CONTENT
               P79O() :: "MG"
               BY CONTENT X
           PERFORM INI
           CALL "ZZZZ"
           CANCEL X
               P79O() :: "MG"
           CALL "ZZZZ"
           CANCEL "ZZZZ"
           PERFORM INI
           INVOKE A "SHOW" USING BY CONTENT X BY CONTENT
               P79O() :: "MG"
               BY CONTENT X
           PERFORM INI
           DISPLAY A :: "CAT" (FUNCTION LOWER-CASE (X)
               P79O() :: "MG"
               X)
           PERFORM INI
           DISPLAY P79C3(FUNCTION LOWER-CASE (X)
               P79O() :: "MG"
               X)
           PERFORM INI
           MOVE FUNCTION ORD-MAX(X
               P79O() :: "MG"
               X) TO CT
           DISPLAY CTX
           PERFORM INI
           IF X =
               P79O() :: "MG"
               AND X = "zzzz" DISPLAY "OK"
               ELSE DISPLAY "WRONG" END-IF
           PERFORM INI
           IF X = "q" OR
               P79O() :: "MG"
               DISPLAY "OK" ELSE DISPLAY "WRONG" END-IF
           PERFORM INI
           EVALUATE X ALSO
               P79O() :: "MG"
               ALSO X
             WHEN "aaaa" ALSO "aaaa" ALSO "zzzz" DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE
               P79O() :: "MG"
             WHEN X DISPLAY "WRONG"
             WHEN "aaaa" DISPLAY "OK"
           END-EVALUATE
           PERFORM INI
           EVALUATE X WHEN
               P79O() :: "MG"
               DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE X ALSO X WHEN "aaaa" ALSO
               P79O() :: "MG"
               DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           PERFORM INI
           EVALUATE X = "aaaa" ALSO "aaaa" =
               P79O() :: "MG"
               ALSO X = "zzzz"
             WHEN TRUE ALSO TRUE ALSO TRUE DISPLAY "OK"
             WHEN OTHER DISPLAY "WRONG"
           END-EVALUATE
           STOP RUN.
       INI.
           MOVE "aaaa" TO X
           MOVE SPACES TO S.
       END PROGRAM P79IDF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AAAA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC X(4).
       01 L2 PIC X(4).
       01 L3 PIC X(4).
       PROCEDURE DIVISION USING L1 L2 L3.
       M-P.
           DISPLAY "AAAA " L1 L2 L3
           GOBACK.
       END PROGRAM AAAA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZZZZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       01 KX REDEFINES K PIC X.
       PROCEDURE DIVISION.
       M-P.
           ADD 1 TO K
           DISPLAY "ZZZZ " KX
           GOBACK.
       END PROGRAM ZZZZ.
       IDENTIFICATION DIVISION.
       CLASS-ID. P79K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P79K
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X(4).
       PROCEDURE DIVISION RETURNING RES.
       M-P.
           MOVE "zzzz" TO X
           MOVE "aaaa" TO RES.
       END METHOD.
       IDENTIFICATION DIVISION.
       METHOD-ID. MG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X(4).
       PROCEDURE DIVISION RETURNING RES.
       M-P.
           MOVE "zzzz" TO X
           MOVE "aaaa" TO RES.
       END METHOD MG.
       IDENTIFICATION DIVISION.
       METHOD-ID. CAT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC X(4).
       01 L2 PIC X(4).
       01 L3 PIC X(4).
       01 RES PIC X(12).
       PROCEDURE DIVISION USING L1 L2 L3
           RETURNING RES.
       M-P.
           MOVE L1 TO RES (1:4)
           MOVE L2 TO RES (5:4)
           MOVE L3 TO RES (9:4).
       END METHOD CAT.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC X(4).
       01 L2 PIC X(4).
       01 L3 PIC X(4).
       PROCEDURE DIVISION USING L1 L2 L3.
       M-P.
           DISPLAY "METHOD " L1 L2 L3.
       END METHOD SHOW.
       END OBJECT.
       END CLASS P79K.
