      *>--- conformance-case
      *> id: evaluate-national-items-in-alphanumeric-alphabet
      *> rules: [2002-SR-14.8.12.2-3, 2014-SR-14.9.12.2-3,
      *>    SR-14.9.13.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate-national-items-in-alphanumeric-alphabet-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR3: "If
      *> literal-3 or identifier-3 is of class national, alphabet-name-1
      *> shall reference an alphabet that defines a national collating
      *> sequence". Identifier-3, LO, is national and REV-A is an
      *> alphanumeric alphabet. The control names REV-N. Fails if the
      *> class of the alphabet is compared with literals only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVNIAA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV-N FOR NATIONAL IS N"C" N"B" N"A"
           ALPHABET REV-A IS "C" "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N  PIC N VALUE N"B".
       01 LO PIC N VALUE N"C".
       01 HI PIC N VALUE N"A".
       PROCEDURE DIVISION.
       MAIN-P.
<<         EVALUATE N WHEN LO THRU HI IN REV-A DISPLAY "IN"
               WHEN OTHER DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
