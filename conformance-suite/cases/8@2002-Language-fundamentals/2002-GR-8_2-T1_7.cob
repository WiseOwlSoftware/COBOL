      *>--- conformance-case
      *> id: 2002-GR-8_2-T1_7
      *> rules: [2014-GR-8.2-T1.7, 2002-GR-8.2-T1.7, 2014-GR-8.2-p1,
      *>    2002-GR-8.2-p1]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.2, table 1: "LC_ALL | Locale-categories LC_COLLATE,
      *> LC_CTYPE, LC_MESSAGES, LC_MONETARY, LC_NUMERIC, and LC_TIME,
      *> and any other categories included in the locale." §2002:8.2 p1:
      *> the categories "control specific aspects of runtime behavior".
      *> SET LOCALE LC_ALL names one locale and then another; after
      *> each, what the current locale decides is what that locale
      *> decides when the program names it:
      *> TIME: LOCALE-TIME without a locale-name. COLLATE:
      *> LOCALE-COMPARE without one. MONEY: an item edited for the
      *> current locale (PICTURE LOCALE without a name). CTYPE:
      *> UPPER-CASE in a program with CHARACTER CLASSIFICATION IS
      *> LOCALE; CANCEL gives that program its initial state, with which
      *> the classification takes effect (§2002:12.2.5.3 GR8).
      *> The harness promises for each category two locales that differ
      *> in it: each block shows both of them, so a category that LC_ALL
      *> leaves alone shows the wrong one once.
      *> What the locales write is their own and is not shown.
      *> Fails if LC_ALL does not switch one of the four categories, or
      *> if a category does not control the element shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCALL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE LT IS SUITE-OTHER-LC-TIME
           LOCALE LC IS SUITE-OTHER-LC-COLLATE
           LOCALE LM IS SUITE-OTHER-LC-MONETARY
           LOCALE LK IS SUITE-OTHER-LC-CTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LETTERS PIC X(26) VALUE "abcdefghijklmnopqrstuvwxyz".
       01 T1 PIC X(40).
       01 T2 PIC X(40).
       01 TN PIC X(40).
       01 C1 PIC X.
       01 C2 PIC X.
       01 CN PIC X.
       01 M1 PIC $Z9 LOCALE IS L1 SIZE IS 20.
       01 M2 PIC $Z9 LOCALE IS LM SIZE IS 20.
       01 MN PIC $Z9 LOCALE SIZE IS 20.
       01 U1 PIC X(80).
       01 U2 PIC X(80).
       01 UN PIC X(80).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LOCALE-TIME("134507" L1) TO T1
           MOVE FUNCTION LOCALE-TIME("134507" LT) TO T2
           MOVE FUNCTION LOCALE-COMPARE("i" "I" L1) TO C1
           MOVE FUNCTION LOCALE-COMPARE("i" "I" LC) TO C2
           MOVE 12 TO M1 M2
           CALL "LCALL1" USING LETTERS U1
           CALL "LCALL2" USING LETTERS U2
           IF T1 = T2 OR C1 = C2 OR M1 = M2 OR U1 = U2
               DISPLAY "THE LOCALES AGREE" END-IF
           SET LOCALE LC_ALL TO LT
           PERFORM SHOW-TIME
           SET LOCALE LC_ALL TO L1
           PERFORM SHOW-TIME
           SET LOCALE LC_ALL TO LC
           PERFORM SHOW-COLLATE
           SET LOCALE LC_ALL TO L1
           PERFORM SHOW-COLLATE
           SET LOCALE LC_ALL TO LM
           PERFORM SHOW-MONEY
           SET LOCALE LC_ALL TO L1
           PERFORM SHOW-MONEY
           SET LOCALE LC_ALL TO LK
           PERFORM SHOW-CTYPE
           SET LOCALE LC_ALL TO L1
           PERFORM SHOW-CTYPE
           STOP RUN.
       SHOW-TIME.
           MOVE FUNCTION LOCALE-TIME("134507") TO TN
           EVALUATE TRUE
               WHEN TN = T1 DISPLAY "TIME L1"
               WHEN TN = T2 DISPLAY "TIME OTHER"
               WHEN OTHER DISPLAY "TIME NEITHER"
           END-EVALUATE.
       SHOW-COLLATE.
           MOVE FUNCTION LOCALE-COMPARE("i" "I") TO CN
           EVALUATE TRUE
               WHEN CN = C1 DISPLAY "COLLATE L1"
               WHEN CN = C2 DISPLAY "COLLATE OTHER"
               WHEN OTHER DISPLAY "COLLATE NEITHER"
           END-EVALUATE.
       SHOW-MONEY.
           MOVE 12 TO MN
           EVALUATE TRUE
               WHEN MN = M1 DISPLAY "MONEY L1"
               WHEN MN = M2 DISPLAY "MONEY OTHER"
               WHEN OTHER DISPLAY "MONEY NEITHER"
           END-EVALUATE.
       SHOW-CTYPE.
           CANCEL "LCALLN"
           CALL "LCALLN" USING LETTERS UN
           EVALUATE TRUE
               WHEN UN = U1 DISPLAY "CTYPE L1"
               WHEN UN = U2 DISPLAY "CTYPE OTHER"
               WHEN OTHER DISPLAY "CTYPE NEITHER"
           END-EVALUATE.
       END PROGRAM LCALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCALL1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           CHARACTER CLASSIFICATION IS LX.
       SPECIAL-NAMES.
           LOCALE LX IS SUITE-LOCALE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LETTERS PIC X(26).
       01 U PIC X(80).
       PROCEDURE DIVISION USING LETTERS U.
       MAIN-P.
           MOVE FUNCTION UPPER-CASE(LETTERS) TO U
           GOBACK.
       END PROGRAM LCALL1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCALL2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           CHARACTER CLASSIFICATION IS LX.
       SPECIAL-NAMES.
           LOCALE LX IS SUITE-OTHER-LC-CTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LETTERS PIC X(26).
       01 U PIC X(80).
       PROCEDURE DIVISION USING LETTERS U.
       MAIN-P.
           MOVE FUNCTION UPPER-CASE(LETTERS) TO U
           GOBACK.
       END PROGRAM LCALL2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCALLN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           CHARACTER CLASSIFICATION IS LOCALE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LETTERS PIC X(26).
       01 U PIC X(80).
       PROCEDURE DIVISION USING LETTERS U.
       MAIN-P.
           MOVE FUNCTION UPPER-CASE(LETTERS) TO U
           GOBACK.
       END PROGRAM LCALLN.
