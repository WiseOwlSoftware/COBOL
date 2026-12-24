      *>--- conformance-case
      *> id: pb7990-numval-c-locale-identified-before-argument
      *> rules: [GR-14.6.4-1, AR-15.68.3-5, 2014-GR-14.6.4-1,
      *>    2014-FMT-15.63.1, 2014-FMT-15.87.1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.6.4 (§2002:14.5.4, §2014:14.6.4): "The item
      *> identification steps that are applicable to that identifier
      *> are evaluated in the following order: 1) locale
      *> identification 2) function evaluation ...", and the
      *> arguments of a function are evaluated within step 2.
      *> NUMVAL-C and TEST-NUMVAL-C with LOCALE and no locale-name
      *> read argument-1 by the current locale (§2023:15.68.3 AR5,
      *> §2002:15.55.2 AR6, §2014:15.63.2 AR6). Step 1 identifies
      *> that locale, en-US, before step 2 runs argument-1's own
      *> function, which sets LC_MONETARY to de-DE.
      *> DERIVATION. "1,234.50" is 1234.50 in en-US and no amount in
      *> de-DE (its decimal separator is the comma). CONTROL reads it
      *> in en-US; NUMVAL-C, whose argument switches the locale, reads
      *> it in the same en-US. SWITCH TOOK EFFECT shows the argument
      *> did set de-DE. TEST-NUMVAL-C is 0, valid, for the same reason.
      *> WHY IT CAN FAIL. A locale read after the argument is evaluated
      *> is de-DE: 0.00 and INVALID (kb/Work PB7990).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P7990SW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE GER IS "de-DE".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(8).
       PROCEDURE DIVISION RETURNING R.
           SET LOCALE LC_MONETARY TO GER
           MOVE "1,234.50" TO R
           GOBACK.
       END FUNCTION P7990SW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7990ORD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE USA IS "en-US".
       REPOSITORY.
           FUNCTION P7990SW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-E PIC Z(5)9.99.
       PROCEDURE DIVISION.
       M-P.
           SET LOCALE LC_MONETARY TO USA
           MOVE FUNCTION NUMVAL-C("1,234.50" LOCALE) TO N-E
           DISPLAY "CONTROL " N-E
           MOVE FUNCTION NUMVAL-C(FUNCTION P7990SW LOCALE) TO N-E
           DISPLAY "NUMVAL-C " N-E
           IF FUNCTION TEST-NUMVAL-C("1,234.50" LOCALE) NOT = 0
               DISPLAY "SWITCH TOOK EFFECT" END-IF
           SET LOCALE LC_MONETARY TO USA
           IF FUNCTION TEST-NUMVAL-C(FUNCTION P7990SW LOCALE) = 0
               DISPLAY "TEST-NUMVAL-C VALID"
           ELSE
               DISPLAY "TEST-NUMVAL-C INVALID" END-IF
           STOP RUN.
       END PROGRAM P7990ORD.
