      *>--- conformance-case
      *> id: rv_integer_functions_in_integer_position
      *> rules: [RV-15.22.1-p2, RV-15.36.1-p2, RV-15.37.1-p2,
      *>    RV-15.43.1-T1.2, RV-15.45.1-p2, RV-15.47.1-p2,
      *>    RV-15.48.1-p2, RV-15.58.1-T1.2, FMT-15.43.2, FMT-15.58.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 15.2 type 5 with 8.4.3.2.3 SR11: an integer
      *> function may stand where an integer operand is required. Why
      *> it can fail: a function typed numeric is refused (COBOL1627).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVINTFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(4).
       01 R-E PIC ZZZ9.
       01 S3 PIC S999.
       01 S1 PIC S9.
       01 D PIC X(8) VALUE "16010102".
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION MOD(
             FUNCTION DATE-OF-INTEGER(1) 100)
           MOVE R TO R-E
           DISPLAY "DATE-OF-INTEGER " R-E
           COMPUTE R = FUNCTION MOD(
             FUNCTION FIND-STRING("ABCD" "C") 2)
           MOVE R TO R-E
           DISPLAY "FIND-STRING " R-E
           COMPUTE R = FUNCTION MOD(
             FUNCTION HIGHEST-ALGEBRAIC(S3) 10)
           MOVE R TO R-E
           DISPLAY "HIGHEST-ALGEBRAIC " R-E
           COMPUTE R = FUNCTION MOD(
             FUNCTION INTEGER-OF-BOOLEAN(B"101") 3)
           MOVE R TO R-E
           DISPLAY "INTEGER-OF-BOOLEAN " R-E
           COMPUTE R = FUNCTION MOD(
             FUNCTION INTEGER-OF-DAY(1601003) 7)
           MOVE R TO R-E
           DISPLAY "INTEGER-OF-DAY " R-E
           COMPUTE R = FUNCTION MOD(
             FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD" D) 7)
           MOVE R TO R-E
           DISPLAY "INTEGER-OF-FORMATTED-DATE " R-E
           COMPUTE R = FUNCTION MOD(
             FUNCTION LOWEST-ALGEBRAIC(S1) 7)
           MOVE R TO R-E
           DISPLAY "LOWEST-ALGEBRAIC " R-E
           COMPUTE R = FUNCTION FACTORIAL(FUNCTION FACTORIAL(3))
           MOVE R TO R-E
           DISPLAY "FACTORIAL " R-E
           STOP RUN.
