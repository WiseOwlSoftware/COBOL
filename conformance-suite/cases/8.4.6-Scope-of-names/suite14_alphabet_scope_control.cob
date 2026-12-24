      *>--- conformance-case
      *> id: suite14_alphabet_scope_control
      *> rules: [2014-SR-8.4.5-p5, SR-8.4.6.1-p4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of suite14-alphabet-out-of-scope. §2014:8.4.5
      *> (§2023:8.4.6.1): an alphabet-name may be referenced in the
      *> source element whose configuration section declares it "or in
      *> any source element contained within that source element".
      *> The program contained in the first one references the word the
      *> first declares. The last program, not contained, declares and
      *> references a word of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WA90DF68.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "IWA90DF68"
           CALL "SWA90DF68"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IWA90DF68.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           IF R IS ASC DISPLAY "IN ASC" END-IF
           GOBACK.
       END PROGRAM IWA90DF68.
       END PROGRAM WA90DF68.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWA90DF68.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AS2 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           IF R IS AS2 DISPLAY "IN AS2" END-IF
           DISPLAY R
           GOBACK.
       END PROGRAM SWA90DF68.
