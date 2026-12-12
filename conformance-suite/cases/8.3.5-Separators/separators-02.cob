      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: w73a-literal-delimiter-not-separated
      *> rules: [SR-8.3.5-5]
      *> portable: unverified
      *>---
      *> kb/Work PB1394 - ISO 8.3.5 rule 5: "The opening delimiter shall
      *>  be immediately preceded by a space, left parenthesis, or
      *>  opening pseudo-text delimiter. The closing delimiter shall be
      *>  immediately followed by one of the separators space, comma,
      *>  semicolon, period, right parenthesis, or closing pseudo-text
      *>  delimiter." DISPLAY "AB"N used to print AB005, MOVE"AB" and IF
      *>  "AB"=A compiled. COBOL2633 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGW73ALD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 5.
       01 A PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY "AB"N.
           MOVE"AB" TO A.
           IF "AB"=A DISPLAY "Y" END-IF.
           STOP RUN.
      *>--- test
      *> id: pb6962-closing-delimiter-glued-comma
      *> rules: [SR-8.3.5-6, 1985-SR-IV.4.2.1-6]
      *>---
      *> kb/Work PB6962 - a closing pseudo-text delimiter is followed by
      *> a separator. §1985:IV.4.2.1 SR6 (cite.py --check: OK) and
      *> §2023:8.3.5 SR6 (OK) name the comma, but a comma or semicolon
      *> is a separator only "immediately followed by a space"
      *> (§1985:IV.4.2.1 SR2, OK). In ==X== BY ==Y==,==Z== the comma
      *> is followed by the opening delimiter, so it is no separator and
      *> the closing delimiter is followed by none: COBOL2573.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6962CO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XX  PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           REPLACE ==XX== BY ==YY==,==ZZ== BY ==WW==.
           DISPLAY "X".
           STOP RUN.
      *>--- test
      *> id: pb6962-closing-delimiter-glued-semicolon
      *> rules: [SR-8.3.5-6, 1985-SR-IV.4.2.1-6]
      *>---
      *> kb/Work PB6962 - a closing pseudo-text delimiter is followed by
      *> a separator. §1985:IV.4.2.1 SR6 (cite.py --check: OK) and
      *> §2023:8.3.5 SR6 (OK) name the comma, but a comma or semicolon
      *> is a separator only "immediately followed by a space"
      *> (§1985:IV.4.2.1 SR2, OK). In ==X== BY ==Y==;==Z== the semicolon
      *> is followed by the opening delimiter, so it is no separator and
      *> the closing delimiter is followed by none: COBOL2573.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6962SE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XX  PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           REPLACE ==XX== BY ==YY==;==ZZ== BY ==WW==.
           DISPLAY "X".
           STOP RUN.
      *>--- test
      *> id: l1c17_colon_separator
      *> rules: [SR-8.3.5-7, 1985-SR-IV.4.2.1-7]
      *> accept: [85]
      *>---
      *> ISO §2023:8.3.5 SR7 — the colon is a separator, required when shown
      *> "The COBOL character colon, except as part of the invocation
      *>  operator, is a separator and is required when shown in the
      *>  general formats."
      *> cite.py --check 8.3.5 "The COBOL character colon, except as
      *>   part of the invocation operator, is a separator and is
      *>   required when shown in the general formats."
      *>   -> OK §2023:8.3.5 SR7
      *> The general format showing the colon (reference modifier):
      *> cite.py --check 8.4.3.3.2 "identifier-1( leftmost-position :
      *>   [ length ] )" -> OK §2023:8.4.3.3.2
      *> Because the colon IS a separator, no space is needed on either
      *> side of it (W-S(2:3)), and spaces may surround it
      *> (W-S (1 : 2)) - both spell the same reference modifier.  The
      *> "required" half is pinned by the negative
      *> l1c17-refmod-colon-missing.
      *>
      *> DERIVED OUTPUT ("ABCDE", 8.4.3.3 leftmost-position : length):
      *>   A=BCD    W-S(2:3)       positions 2..4
      *>   B=AB     W-S (1 : 2)    positions 1..2
      *>   C=CDE    W-S(3:)        length omitted: 3..end
      *>   D=B      W-E (2)(1:1)   subscript then modifier: "BB"(1:1)
      *>   E=CD     W-S(W-I:W-I - 1) with W-I = 3: expressions around
      *>            the colon, (3:2)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C17J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S  PIC X(5) VALUE "ABCDE".
       01 W-TV PIC X(6) VALUE "AABBCC".
       01 W-T REDEFINES W-TV.
          05 W-E PIC XX OCCURS 3 TIMES.
       01 W-I  PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "A=" W-S(2:3).
           DISPLAY "B=" W-S (1 : 2).
           DISPLAY "C=" W-S(3:).
           DISPLAY "D=" W-E (2)(1:1).
           DISPLAY "E=" W-S(W-I:W-I - 1).
           EXIT PROGRAM.
       END PROGRAM L1C17J.
