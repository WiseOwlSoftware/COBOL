      *>--- conformance-case
      *> id: user_defined_word_of_each_type_2014
      *> rules: [2014-GR-8.3.1.1.1-p2, GR-8.3.2.2-p2, 2014-GR-8.4-p1,
      *>    GR-8.4.1-p1]
      *> accept: {from: 2014}
      *> requires: [A.3-25, A.3-40, A.4.5, A.4.9, A.4.10, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:8.3.1.1.1 p2 (§2023:8.3.2.2 p2): the types of
      *> user-defined words. The program defines a word of each type of
      *> the 2014 list but the screen-name, which has tests of its own
      *> (scr-show-global-subordinate-screen-name), and refers to each:
      *> "The reserved words and types of names specified in 8.3,
      *> Lexical elements, are forms of reference." (§2014:8.4 p1,
      *> §2023:8.4.1 p1). The letters after W are the type:
      *>   WALF alphabet-name             WCLO class-name of a class
      *>   WCLT class-name of a condition WCVN compilation-variable-name
      *>   WCND condition-name            WCON constant-name
      *>   WDAT data-name                 WDLS dynamic-length-structure-
      *>                                       name
      *>   WFIL file-name                 WFPR function-prototype-name
      *>   WIDX index-name                WIFC interface-name
      *>   WLOC locale-name               WMTH method-name
      *>   WMNE mnemonic-name             WORD ordering-name
      *>   WPAR paragraph-name            WPRM parameter-name
      *>   WPGM program-name              WPPR program-prototype-name
      *>   WPRO property-name             WKEY record-key-name
      *>   WREC record-name               WREP report-name
      *>   WSEC section-name              WSYM symbolic-character
      *>   WTYP type-name                 WUFN user-function-name
      *> and 01, 05, 77 and 88 are level-numbers.
      *> Each line displayed is the effect of the words it names.
      *> PERFORM WSEC shows the two paragraphs of the section and
      *> PERFORM WPAR the second alone. WSYM is position 43 of
      *> STANDARD-1, the asterisk. WPRO holds 5, WFPR adds 1 to the 3
      *> of WDAT and WUFN doubles it. The key WKEY is KB and then KA, so
      *> that "12" in WREC finds the record "12ONE". The file of WREP
      *> has no line of its own here: the last line shows that INITIATE,
      *> GENERATE and TERMINATE were executed. SET LOCALE names WLOC and
      *> has no line either. The clauses of the SPECIAL-NAMES paragraph
      *> stand in the order of the general format of 2014
      *> (§2014:12.3.6.1), which is not that of 2002. A compiler that
      *> lacks a type of word refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WPPR IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC 9.
       PROCEDURE DIVISION USING LK-A.
       END PROGRAM WPPR.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. WFPR IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-B PIC 9.
       01  LK-R PIC 9.
       PROCEDURE DIVISION USING LK-B RETURNING LK-R.
       END FUNCTION WFPR.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WIFC.
       PROCEDURE DIVISION.
       METHOD-ID. WMTH.
       PROCEDURE DIVISION.
       END METHOD WMTH.
       END INTERFACE WIFC.
       IDENTIFICATION DIVISION.
       CLASS-ID. WCLO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE WIFC.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS WIFC.
       PROCEDURE DIVISION.
       METHOD-ID. WMTH.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "WMTH OF WCLO"
           GOBACK.
       END METHOD WMTH.
       METHOD-ID. GET PROPERTY WPRO.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-V PIC 9.
       PROCEDURE DIVISION RETURNING LK-V.
       G-P.
           MOVE 5 TO LK-V
           GOBACK.
       END METHOD.
       END FACTORY.
       END CLASS WCLO.
       IDENTIFICATION DIVISION.
       CLASS-ID. WCLP USING WPRM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WPRM.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. CALL-IT.
       PROCEDURE DIVISION.
       C-P.
           DISPLAY "THROUGH WPRM"
           INVOKE WPRM "WMTH"
           GOBACK.
       END METHOD CALL-IT.
       END FACTORY.
       END CLASS WCLP.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. WUFN.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-X PIC 9.
       01  LK-R PIC 9.
       PROCEDURE DIVISION USING LK-X RETURNING LK-R.
       U-P.
           COMPUTE LK-R = LK-X * 2
           GOBACK.
       END FUNCTION WUFN.
       >>DEFINE WCVN AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET WALF IS STANDARD-1
           CLASS WCLT IS "0" THRU "9"
           DYNAMIC LENGTH STRUCTURE WDLS IS PREFIXED
           LOCALE WLOC IS SUITE-LOCALE
           SUITE-DISPLAY-DEVICE IS WMNE
           SYMBOLIC CHARACTERS WSYM IS 43 IN WALF
           ORDER TABLE WORD IS SUITE-ORDER-TABLE.
       REPOSITORY.
           CLASS WCLO
           CLASS WCLP
           CLASS WEXP EXPANDS WCLP USING WCLO
           INTERFACE WIFC
           PROGRAM WPPR
           FUNCTION WFPR
           FUNCTION WUFN
           PROPERTY WPRO.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WFIL ASSIGN TO "M11WFIL.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS WKEY SOURCE IS KB KA.
           SELECT PRT ASSIGN TO "M11WPRT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  WFIL.
       01  WREC.
           05  KA PIC X.
           05  KB PIC X.
           05  KD PIC X(3).
       FD  PRT REPORT IS WREP.
       WORKING-STORAGE SECTION.
       01  WCON CONSTANT AS "CONSTANT".
       77  WDAT PIC 9 VALUE 3.
           88  WCND VALUE 3.
       01  WTYP IS TYPEDEF PIC X(4).
       01  T-ITEM TYPE WTYP.
       01  TAB VALUE "ABC".
           05  EL PIC X OCCURS 3 TIMES INDEXED BY WIDX.
       01  D-ITEM PIC X DYNAMIC LENGTH WDLS.
       01  O-REF USAGE OBJECT REFERENCE WIFC.
       01  E PIC Z.
       01  W-X PIC X VALUE "7".
       REPORT SECTION.
       RD  WREP.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           PERFORM WSEC
           PERFORM WPAR
           DISPLAY "WMNE" UPON WMNE
           DISPLAY WCON
           DISPLAY "WSYM " WSYM
           IF W-X IS WCLT DISPLAY "WCLT" END-IF
           IF WCND DISPLAY "WCND" END-IF
       >>IF WCVN = 1
           DISPLAY "WCVN"
       >>END-IF
           MOVE "TYPE" TO T-ITEM
           DISPLAY T-ITEM
           MOVE "WDLS" TO D-ITEM
           DISPLAY D-ITEM
           SET WIDX TO 2
           DISPLAY "WIDX " EL (WIDX)
           SET LOCALE LC_NUMERIC TO WLOC
           IF FUNCTION STANDARD-COMPARE ("a" "a" WORD) = "="
               DISPLAY "WORD"
           END-IF
           SET O-REF TO WCLO
           INVOKE O-REF "WMTH"
           MOVE WPRO OF WCLO TO E
           DISPLAY "WPRO " E
           INVOKE WEXP "CALL-IT"
           CALL WPPR USING WDAT
           MOVE FUNCTION WFPR (WDAT) TO E
           DISPLAY "WFPR " E
           MOVE FUNCTION WUFN (WDAT) TO E
           DISPLAY "WUFN " E.
       FILE-P.
           OPEN OUTPUT WFIL
           MOVE "12ONE" TO WREC
           WRITE WREC INVALID KEY DISPLAY "?" END-WRITE
           MOVE "21TWO" TO WREC
           WRITE WREC INVALID KEY DISPLAY "?" END-WRITE
           CLOSE WFIL
           OPEN INPUT WFIL
           MOVE "12" TO WREC
           READ WFIL KEY IS WKEY INVALID KEY DISPLAY "?" END-READ
           DISPLAY "WKEY " KD
           CLOSE WFIL
           OPEN OUTPUT PRT
           INITIATE WREP
           GENERATE DET
           TERMINATE WREP
           CLOSE PRT
           DISPLAY "WREP"
           STOP RUN.
       WSEC SECTION.
       FIRST-P.
           DISPLAY "WSEC".
       WPAR.
           DISPLAY "WPAR".
       END PROGRAM WPGM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WPPR.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC 9.
       PROCEDURE DIVISION USING LK-A.
       P-P.
           DISPLAY "WPPR"
           GOBACK.
       END PROGRAM WPPR.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. WFPR.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-B PIC 9.
       01  LK-R PIC 9.
       PROCEDURE DIVISION USING LK-B RETURNING LK-R.
       F-P.
           COMPUTE LK-R = LK-B + 1
           GOBACK.
       END FUNCTION WFPR.
