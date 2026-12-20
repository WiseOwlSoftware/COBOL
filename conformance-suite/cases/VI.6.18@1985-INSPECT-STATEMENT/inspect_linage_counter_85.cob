      *>--- conformance-case
      *> id: inspect_linage_counter_85
      *> rules: [1985-SR-VI.6.18.3-1, 1985-SR-VI.6.18.3-2,
      *>     1985-GR-VII.1.3.7-p1, 1985-GR-VII.3.7.4-9]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.18.3 SR1/SR2 with LINAGE-COUNTER as identifier-1
      *> (TALLYING only) and as identifier-3, -4 and -5 (kb/Work PB7370).
      *> §1985:VII.1.3.7 "The implicit description is that of an unsigned
      *>   integer whose size is equal to the size of integer-1 or the data
      *>   item referenced by data-name-1 in the LINAGE clause"; no usage
      *>   is stated, so §1985:VI.5.14.4 GR6 "the usage is implicitly
      *>   DISPLAY", which SR1 and SR2 admit.
      *> OPEN OUTPUT sets LINAGE-COUNTER to one (§1985:VII.3.7.4 GR9d), so
      *>   with LINAGE IS 10 (integer-1 has two digits) its characters
      *>   are "01".
      *> Derivations over S = "01020304":
      *> A: TALLYING ALL "01" -> one occurrence (positions 1-2) -> 0001.
      *>    Fails if the register is refused, deferred or read as "1".
      *> B: INSPECT LINAGE-COUNTER TALLYING FOR ALL "1": "01" holds one
      *>    "1" -> 0002. Fails if identifier-1 is not the register.
      *> C: TALLYING ALL "0" BEFORE "01": the first "01" starts at
      *>    position 1, so no character is examined -> stays 0002.
      *> D: REPLACING ALL "01" BY "XX" -> XX020304.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPLC85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF1 ASSIGN TO "insplc85.lst".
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
