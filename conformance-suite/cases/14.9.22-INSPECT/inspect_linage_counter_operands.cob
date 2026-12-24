      *>--- conformance-case
      *> id: inspect_linage_counter_operands
      *> rules: [SR-14.9.22.3-1, SR-14.9.22.3-2, GR-8.4.3.14.4-1,
      *>     GR-13.18.34.4-7]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.22.3 SR1/SR2 with LINAGE-COUNTER as identifier-1
      *> (TALLYING only) and as identifier-3, -4 and -5 (kb/Work PB7370).
      *> SR2 "Identifier-3, ... , identifier-n shall reference an
      *>   elementary item described implicitly or explicitly as usage
      *>   display or national" -> OK  §2023:14.9.22.3 SR2
      *> §2023:8.4.3.14.4 GR1 "LINAGE-COUNTER references a temporary
      *>   unsigned integer data item of class and category numeric whose
      *>   size is equal to the page size specified in the LINAGE clause"
      *>   -> OK  §2023:8.4.3.14.4 GR1. No usage is stated, so it is
      *>   implicitly display: §2023:13.18.60.3 SR13 "a USAGE DISPLAY
      *>   clause is implied". The 1985 twin is
      *>   VI.6.18@1985-INSPECT-STATEMENT/inspect_linage_counter_85.
      *> §2023:13.18.34.4 GR7d: OPEN OUTPUT sets LINAGE-COUNTER to one, so
      *>   with LINAGE IS 10 its characters are "01" (two digits).
      *> Derivations over S = "01020304":
      *> A: TALLYING ALL "01" -> one occurrence (positions 1-2) -> 0001.
      *>    Fails if the register is refused, deferred or read as "1".
      *> B: INSPECT LINAGE-COUNTER TALLYING FOR ALL "1": "01" holds one
      *>    "1" -> 0002. Fails if identifier-1 is not the register.
      *> C: TALLYING ALL "0" BEFORE "01": the first "01" starts at
      *>    position 1, so no character is examined -> stays 0002.
      *> D: REPLACING ALL "01" BY "XX" -> XX020304.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPLINC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF1 ASSIGN TO "insplinc.lst".
       DATA DIVISION.
       FILE SECTION.
       FD  LF1 LINAGE IS 10 LINES.
       01  LR              PIC X(5).
       WORKING-STORAGE SECTION.
       01  S               PIC X(8) VALUE "01020304".
       01  N               PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           OPEN OUTPUT LF1.
           INSPECT S TALLYING N FOR ALL LINAGE-COUNTER OF LF1.
           DISPLAY "A " N.
           INSPECT LINAGE-COUNTER TALLYING N FOR ALL "1".
           DISPLAY "B " N.
           INSPECT S TALLYING N FOR ALL "0" BEFORE LINAGE-COUNTER.
           DISPLAY "C " N.
           INSPECT S REPLACING ALL LINAGE-COUNTER BY "XX".
           DISPLAY "D " S.
           CLOSE LF1.
           STOP RUN.
