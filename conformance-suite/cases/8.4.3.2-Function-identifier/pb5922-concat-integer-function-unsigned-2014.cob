*>--- conformance-case
*> id: pb5922-concat-integer-function-unsigned-2014
*> rules: [SR-8.4.3.2.3-12]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB5922. §2014:8.4.2.2.2 SR12: "An integer function other than the
      *> integer form of the ABS function shall not be specified where an unsigned integer is required."
      *>   cite.py: OK  §2014:8.4.2.2.2 SR12
      *> FUNCTION CONCAT begins in COBOL-2023, so the program is refused at --std 2014 for the function (COBOL1502) and draws no second
      *> message by CONCAT's own argument rules, which are rules of 2023 (kb/Work PB9223).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922U14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(10).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT(FUNCTION INTEGER(3) "A") TO W
           STOP RUN.
