      *>--- conformance-case
      *> id: pb1547-data-address-receiving-set-down-by
      *> rules: [2002-SR-8.4.2.11.2-5, 2014-SR-8.4.2.11.2-6, SR-8.4.3.11.3-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1547-data-address-receiving-set-down-by-control
      *>---
      *> kb/Work PB1547 - §2023:8.4.3.11.3 SR5 (§2002:8.4.2.11.2 SR5, §2014:8.4.2.11.2 SR6): "This identifier format shall not be
      *>   specified as a receiving operand." SET ... DOWN BY is the data-pointer-arithmetic format.
      *>   ADDRESS OF W stands in its receiving position, so the statement is refused by that rule: COBOL3979.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1547A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 V PIC X(4) VALUE "ABCD".
       01 W PIC X(4) BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           SET ADDRESS OF W TO ADDRESS OF V
<<         SET ADDRESS OF W DOWN BY 1
           STOP RUN.
