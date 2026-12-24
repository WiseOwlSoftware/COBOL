      *>--- conformance-case
      *> id: 2002-GR-8_2-p12
      *> rules: [2002-GR-8.2-p12, GR-8.2.1-p12]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.2 p12, §2023:8.2.1 p12: the correspondence of
      *> alphanumeric and national characters that a locale has "is used
      *> in converting alphanumeric characters to national characters
      *> in locale-based evaluation of a relation condition".
      *> Two programs compare the alphanumeric "i" with national
      *> characters. The national program collating sequence of each is
      *> a locale, so the comparison is locale-based
      *> (§2002:8.8.4.1.1.8, §2023:8.8.4.2.9). The converted "i" is
      *> N"i", and it stands to N"I" as LOCALE-COMPARE puts them in the
      *> same locale. The harness promises that the two locales put i
      *> and I in opposite orders, so the two results differ. Which
      *> locale has which order is not shown.
      *> Fails if the operand is compared by its own codes instead of
      *> as the character it corresponds to (ANOTHER CHARACTER), or if
      *> the converted operand is compared without the locale (one
      *> program is NOT AS THE FUNCTION and THE LOCALES AGREE).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC X.
       01 R2 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "LOCCMP1" USING R1
           CALL "LOCCMP2" USING R2
           IF R1 = R2
               DISPLAY "THE LOCALES AGREE"
           ELSE
               DISPLAY "THE LOCALES DIFFER"
           END-IF
           STOP RUN.
       END PROGRAM LOCCMP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCCMP1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NS.
       SPECIAL-NAMES.
           ALPHABET NS FOR NATIONAL IS LOCALE L1
           LOCALE L1 IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X VALUE "i".
       01 WS-N PIC N VALUE N"I".
       01 WS-SAME PIC N VALUE N"i".
       01 F PIC X.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION USING R.
       MAIN-PARA.
           IF WS-A = WS-SAME
               DISPLAY "THE CORRESPONDING CHARACTER"
           ELSE
               DISPLAY "ANOTHER CHARACTER"
           END-IF
           MOVE ">" TO R
           IF WS-A < WS-N MOVE "<" TO R END-IF
           MOVE FUNCTION LOCALE-COMPARE (WS-A WS-N L1) TO F
           IF F = R
               DISPLAY "AS THE FUNCTION"
           ELSE
               DISPLAY "NOT AS THE FUNCTION"
           END-IF
           GOBACK.
       END PROGRAM LOCCMP1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCCMP2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NS.
       SPECIAL-NAMES.
           ALPHABET NS FOR NATIONAL IS LOCALE L1
           LOCALE L1 IS SUITE-OTHER-LC-COLLATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X VALUE "i".
       01 WS-N PIC N VALUE N"I".
       01 WS-SAME PIC N VALUE N"i".
       01 F PIC X.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION USING R.
       MAIN-PARA.
           IF WS-A = WS-SAME
               DISPLAY "THE CORRESPONDING CHARACTER"
           ELSE
               DISPLAY "ANOTHER CHARACTER"
           END-IF
           MOVE ">" TO R
           IF WS-A < WS-N MOVE "<" TO R END-IF
           MOVE FUNCTION LOCALE-COMPARE (WS-A WS-N L1) TO F
           IF F = R
               DISPLAY "AS THE FUNCTION"
           ELSE
               DISPLAY "NOT AS THE FUNCTION"
           END-IF
           GOBACK.
       END PROGRAM LOCCMP2.
