      *>--- conformance-case
      *> id: suite14-alphabet-out-of-scope
      *> rules: [2014-SR-8.4.5-p5, SR-8.4.6.1-p4]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_alphabet_scope_control
      *> source-format: fixed
      *>---
      *> §2014:8.4.5 (§2023:8.4.6.1): a word declared within a
      *> configuration section "may be referenced only by statements
      *> and entries either in that source element that contains a
      *> configuration section or in any source element contained
      *> within that source element". The alphabet-name ASC is declared
      *> in the first program, and the marked statement is in a program
      *> the first does not contain.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WC564C41.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "IWC564C41"
           CALL "SWC564C41"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IWC564C41.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           IF R IS ASC DISPLAY "IN ASC" END-IF
           GOBACK.
       END PROGRAM IWC564C41.
       END PROGRAM WC564C41.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWC564C41.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AS2 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF R IS ASC DISPLAY "IN ASC" END-IF
           DISPLAY R
           GOBACK.
       END PROGRAM SWC564C41.
