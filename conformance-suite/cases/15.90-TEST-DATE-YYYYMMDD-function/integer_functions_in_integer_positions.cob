      *>--- conformance-case
      *> id: integer_functions_in_integer_positions
      *> rules: [RV-15.90.1-p2, RV-15.91.1-p2, RV-15.92.1-p2,
      *>    RV-15.93.1-p2, RV-15.94.1-p2, RV-15.95.1-p2,
      *>    RV-15.100.1-p2, RV-15.98.1-p2, RV-15.6-T21.75,
      *>    RV-15.6-T21.84, RV-15.6-T21.85, RV-15.6-T21.94,
      *>    RV-15.70.1-p2, RV-15.71.1-p2, RV-15.72.1-p2, RV-15.81.1-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.90.1 p2 (RV-15.90.1-p2): "The type
      *> of this function is integer."
      *> ISO/IEC 1989:2023 §2023:15.91.1 p2 (RV-15.91.1-p2): "The type
      *> of this function is integer."
      *> Each function of type integer stands where only an integer
      *> operand is allowed, as an argument of MOD. A function typed
      *> numeric is refused there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFNS.
      *> ORD reads the collating sequence: the program names its own,
      *> in which "A" is first.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. PROGRAM COLLATING SEQUENCE IS FIX.
       SPECIAL-NAMES.
           ALPHABET FIX IS "A" "B".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(9).
       01 D PIC X(8) VALUE "16010201".
       01 RE PIC Z(8)9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION MOD(
               FUNCTION TEST-DATE-YYYYMMDD(20240231) 10)
           MOVE R TO RE
           DISPLAY "TEST-DATE  " RE
           COMPUTE R = FUNCTION MOD(
               FUNCTION TEST-DAY-YYYYDDD(2023366) 10)
           MOVE R TO RE
           DISPLAY "TEST-DAY   " RE
           COMPUTE R = FUNCTION MOD(
               FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD" "20241301")
               10)
           MOVE R TO RE
           DISPLAY "TEST-FDT   " RE
           COMPUTE R = FUNCTION MOD(FUNCTION TEST-NUMVAL("12A") 10)
           MOVE R TO RE
           DISPLAY "TEST-NV    " RE
           COMPUTE R = FUNCTION MOD(FUNCTION TEST-NUMVAL-C("$1A") 10)
           MOVE R TO RE
           DISPLAY "TEST-NV-C  " RE
           COMPUTE R = FUNCTION MOD(FUNCTION TEST-NUMVAL-F("X") 10)
           MOVE R TO RE
           DISPLAY "TEST-NV-F  " RE
           COMPUTE R = FUNCTION MOD(
               FUNCTION YEAR-TO-YYYY(45 50 1995) 10)
           MOVE R TO RE
           DISPLAY "YEAR       " RE
           COMPUTE R = FUNCTION MOD(FUNCTION DATE-OF-INTEGER(1) 10000)
           MOVE R TO RE
           DISPLAY "DATE-OF-INT" RE
           COMPUTE R = FUNCTION MOD(FUNCTION FACTORIAL(4) 5)
           MOVE R TO RE
           DISPLAY "FACTORIAL  " RE
           COMPUTE R = FUNCTION MOD(FUNCTION FIND-STRING("abcab" "ca")
               10)
           MOVE R TO RE
           DISPLAY "FIND-STRING" RE
           COMPUTE R = FUNCTION MOD(
               FUNCTION INTEGER-OF-DAY(1601032) 100)
           MOVE R TO RE
           DISPLAY "INT-OF-DAY " RE
           COMPUTE R = FUNCTION MOD(
               FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD" D)
               100)
           MOVE R TO RE
           DISPLAY "INT-OF-FD  " RE
           COMPUTE R = FUNCTION MOD(
               FUNCTION ORD("A") 10)
           MOVE R TO RE
           DISPLAY "ORD        " RE
           COMPUTE R = FUNCTION MOD(
               FUNCTION ORD-MAX(3 9 5) 10)
           MOVE R TO RE
           DISPLAY "ORD-MAX    " RE
           COMPUTE R = FUNCTION MOD(
               FUNCTION ORD-MIN(3 9 1) 10)
           MOVE R TO RE
           DISPLAY "ORD-MIN    " RE
           COMPUTE R = FUNCTION MOD(
               FUNCTION SIGN(4.5) 10)
           MOVE R TO RE
           DISPLAY "SIGN       " RE
           STOP RUN.
